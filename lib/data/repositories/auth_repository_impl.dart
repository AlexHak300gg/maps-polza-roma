import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../database/app_database.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AppDatabase _database;
  final SharedPreferences _prefs;

  AuthRepositoryImpl({
    required AppDatabase database,
    required SharedPreferences prefs,
  })  : _database = database,
        _prefs = prefs;

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  User _mapUserFromData(Map<String, dynamic> data) {
    return User(
      id: data['id'],
      fullName: data['full_name'],
      email: data['email'],
      phone: data['phone'],
      avatarPath: data['avatar_path'],
    );
  }

  @override
  Future<User?> login(String email, String password) async {
    try {
      final passwordHash = _hashPassword(password);
      final userData = await _database.getUserByEmail(email);

      if (userData == null) {
        return null;
      }

      if (userData['password_hash'] != passwordHash) {
        return null;
      }

      // Save login state
      await _prefs.setBool(AppConstants.isLoggedInKey, true);
      await _prefs.setString(AppConstants.userEmailKey, userData['email']);

      return _mapUserFromData(userData);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<User?> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final existingUser = await _database.getUserByEmail(email);
      if (existingUser != null) {
        return null;
      }

      final passwordHash = _hashPassword(password);
      final now = DateTime.now().millisecondsSinceEpoch;

      final userData = {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'password_hash': passwordHash,
        'created_at': now,
      };

      final id = await _database.insertUser(userData);

      // Save login state
      await _prefs.setBool(AppConstants.isLoggedInKey, true);
      await _prefs.setString(AppConstants.userEmailKey, email);

      return User(
        id: id,
        fullName: fullName,
        email: email,
        phone: phone,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final email = _prefs.getString(AppConstants.userEmailKey);
      if (email == null) {
        return null;
      }

      final userData = await _database.getUserByEmail(email);
      if (userData == null) {
        return null;
      }

      return _mapUserFromData(userData);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? avatarPath,
  }) async {
    final currentUser = await getCurrentUser();
    if (currentUser == null) {
      throw Exception('No user logged in');
    }

    final userData = await _database.getUserById(currentUser.id);
    if (userData == null) {
      throw Exception('User not found');
    }

    final updatedData = {
      'full_name': fullName ?? userData['full_name'],
      'email': email ?? userData['email'],
      'phone': phone ?? userData['phone'],
      'avatar_path': avatarPath ?? userData['avatar_path'],
    };

    await _database.updateUser(currentUser.id, updatedData);
  }

  @override
  Future<void> logout() async {
    await _prefs.remove(AppConstants.isLoggedInKey);
    await _prefs.remove(AppConstants.userEmailKey);
    await _prefs.remove(AppConstants.userNameKey);
  }

  @override
  Future<bool> isLoggedIn() async {
    return _prefs.getBool(AppConstants.isLoggedInKey) ?? false;
  }
}