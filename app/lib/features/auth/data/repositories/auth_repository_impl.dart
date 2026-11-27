import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_mock_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthMockDataSource dataSource;
  final TokenStorage tokenStorage;

  AuthRepositoryImpl({required this.dataSource, required this.tokenStorage});

  @override
  Future<User> loginStudent({required String email, required String password}) async {
    final user = await dataSource.loginStudent(email: email, password: password);
    await tokenStorage.saveSession(token: 'mock-token-${user.id}', role: user.role.name, userId: user.id);
    return user;
  }

  @override
  Future<User> registerStudent({required String fullName, required String email, required String password}) async {
    final user = await dataSource.registerStudent(fullName: fullName, email: email, password: password);
    await tokenStorage.saveSession(token: 'mock-token-${user.id}', role: user.role.name, userId: user.id);
    return user;
  }

  @override
  Future<User> loginStaff({required String identifier, required String password}) async {
    final user = await dataSource.loginStaff(identifier: identifier, password: password);
    await tokenStorage.saveSession(token: 'mock-token-${user.id}', role: user.role.name, userId: user.id);
    return user;
  }

  @override
  Future<User?> getCurrentUser() => dataSource.getCurrentUser();

  @override
  Future<void> logout() async {
    await dataSource.logout();
    await tokenStorage.clear();
  }
}
