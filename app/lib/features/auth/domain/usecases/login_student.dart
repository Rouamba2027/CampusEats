import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginStudent {
  final AuthRepository repository;

  const LoginStudent(this.repository);

  Future<User> call({required String email, required String password}) {
    return repository.loginStudent(email: email, password: password);
  }
}
