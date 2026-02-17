import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phone,
    super.avatarPath,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullName: json['fullName'],
      email: json['email'],
      phone: json['phone'],
      avatarPath: json['avatarPath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'avatarPath': avatarPath,
    };
  }

  factory UserModel.fromUser(User user) {
    return UserModel(
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      phone: user.phone,
      avatarPath: user.avatarPath,
    );
  }

  factory UserModel.fromDatabase(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'],
      fullName: data['fullName'],
      email: data['email'],
      phone: data['phone'],
      avatarPath: data['avatarPath'],
    );
  }

  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  User toUser() {
    return User(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      avatarPath: avatarPath,
    );
  }
}