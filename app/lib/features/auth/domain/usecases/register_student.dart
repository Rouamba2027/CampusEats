import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterStudent {
  final AuthRepository repository;

  const RegisterStudent(this.repository);

  Future<User> call({
    required String fullName,
    required String email,
    required String password,
  }) {
    return repository.registerStudent(
      fullName: fullName,
      email: email,
      password: password,
    );
  }
}
