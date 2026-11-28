import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  /// Fournit le jeton de notification de l'appareil, retiré du serveur à la déconnexion.
  final Future<String?> Function()? fcmTokenProvider;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
    this.fcmTokenProvider,
  });

  @override
  Future<User> loginStudent({required String email, required String password}) async {
    final response = await remoteDataSource.loginStudent(email: email, password: password);
    await tokenStorage.saveSession(
      token: response.token,
      role: response.user.role.name,
      userId: response.user.id,
      refreshToken: response.refreshToken,
    );
    return response.user;
  }

  @override
  Future<User> registerStudent({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await remoteDataSource.registerStudent(
      fullName: fullName,
      email: email,
      password: password,
    );
    await tokenStorage.saveSession(
      token: response.token,
      role: response.user.role.name,
      userId: response.user.id,
      refreshToken: response.refreshToken,
    );
    return response.user;
  }

  @override
  Future<User> loginStaff({required String identifier, required String password}) async {
    final response = await remoteDataSource.loginStaff(identifier: identifier, password: password);
    await tokenStorage.saveSession(
      token: response.token,
      role: response.user.role.name,
      userId: response.user.id,
      refreshToken: response.refreshToken,
    );
    return response.user;
  }

  @override
  Future<User?> getCurrentUser() async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) return null;
    final user = await remoteDataSource.getCurrentUser();
    if (user == null) {
      await tokenStorage.clear();
    }
    return user;
  }

  @override
  Future<void> logout() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      final fcmToken = await fcmTokenProvider?.call();
      await remoteDataSource.logout(
        refreshToken: refreshToken,
        fcmToken: fcmToken,
      );
    }
    await tokenStorage.clear();
  }
}
