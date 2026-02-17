import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> login(String email, String password);
  Future<User?> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  });
  Future<User?> getCurrentUser();
  Future<void> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? avatarPath,
  });
  Future<void> logout();
  Future<bool> isLoggedIn();
}