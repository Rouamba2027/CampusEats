import '../entities/user.dart';

abstract class AuthRepository {
  Future<void> requestPasswordReset({required String email});
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
  Future<User> loginStudent({required String email, required String password});
  Future<User> registerStudent({
    required String fullName,
    required String email,
    required String password,
  });
  Future<User> loginStaff({
    required String identifier,
    required String password,
  });
  Future<User?> getCurrentUser();
  Future<void> logout();
}
