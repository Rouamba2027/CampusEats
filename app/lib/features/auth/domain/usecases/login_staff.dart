import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginStaff {
  final AuthRepository repository;

  const LoginStaff(this.repository);

  Future<User> call({required String identifier, required String password}) {
    return repository.loginStaff(identifier: identifier, password: password);
  }
}
