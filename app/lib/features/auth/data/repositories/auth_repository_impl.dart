import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  AuthRepositoryImpl({required this.remoteDataSource, required this.tokenStorage});

  @override
  Future<User> loginStudent({required String email, required String password}) async {
    final response = await remoteDataSource.loginStudent(email: email, password: password);
    await _persistUser(response.user, response.token);
    return response.user;
  }

  @override
  Future<User> registerStudent({required String fullName, required String email, required String password}) async {
    final response = await remoteDataSource.registerStudent(fullName: fullName, email: email, password: password);
    await _persistUser(response.user, response.token);
    return response.user;
  }

  @override
  Future<User> loginStaff({required String identifier, required String password}) async {
    final response = await remoteDataSource.loginStaff(identifier: identifier, password: password);
    await _persistUser(response.user, response.token);
    return response.user;
  }

  @override
  Future<User?> getCurrentUser() async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) return null;

    try {
      final user = await remoteDataSource.getCurrentUser();
      if (user != null) return user;
    } catch (_) {}

    final storedUser = await _restoreFromStorage();
    if (storedUser == null) {
      await tokenStorage.clear();
      return null;
    }
    return storedUser;
  }

  @override
  Future<void> logout() async {
    await tokenStorage.clear();
  }

  Future<void> _persistUser(User user, String token) {
    return tokenStorage.saveSession(
      token: token,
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
