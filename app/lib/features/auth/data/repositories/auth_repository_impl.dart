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
    await _persistUser(user);
    return user;
  }

  @override
  Future<User> registerStudent({required String fullName, required String email, required String password}) async {
    final user = await dataSource.registerStudent(fullName: fullName, email: email, password: password);
    await _persistUser(user);
    return user;
  }

  @override
  Future<User> loginStaff({required String identifier, required String password}) async {
    final user = await dataSource.loginStaff(identifier: identifier, password: password);
    await _persistUser(user);
    return user;
  }

  @override
  Future<User?> getCurrentUser() async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) return null;

    final user = await dataSource.getCurrentUser();
    if (user != null) return user;

    final storedUser = await _restoreFromStorage();
    if (storedUser == null) {
      await tokenStorage.clear();
      return null;
    }

    dataSource.restoreSession(storedUser);
    return storedUser;
  }

  @override
  Future<void> logout() async {
    await dataSource.logout();
    await tokenStorage.clear();
  }

  Future<void> _persistUser(User user) {
    return tokenStorage.saveSession(
      token: 'mock-token-${user.id}',
      role: user.role.name,
      userId: user.id,
      fullName: user.fullName,
      email: user.email,
      identifier: user.identifier,
    );
  }

  Future<User?> _restoreFromStorage() async {
    final id = await tokenStorage.getUserId();
    final roleName = await tokenStorage.getRole();
    final fullName = await tokenStorage.getFullName();
    final email = await tokenStorage.getEmail();
    final identifier = await tokenStorage.getIdentifier();
    if (id == null || roleName == null || fullName == null || email == null) return null;

    final role = UserRole.values.where((r) => r.name == roleName).cast<UserRole?>().firstOrNull;
    if (role == null) return null;

    return User(id: id, fullName: fullName, email: email, role: role, identifier: identifier);
  }
}
