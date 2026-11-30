import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

class AuthResponse {
  final UserModel user;
  final String token;
  final String? refreshToken;

  const AuthResponse(
      {required this.user, required this.token, this.refreshToken});
}

class AuthRemoteDataSource {
  final DioClient dioClient;

  AuthRemoteDataSource({required this.dioClient});

  Dio get _dio => dioClient.dio;

  Future<void> requestPasswordReset({required String email}) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        '/auth/reset-password',
        data: {'email': email, 'code': code, 'newPassword': newPassword},
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<AuthResponse> loginStudent({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      final token = data['token'] as String;
      final refreshToken = data['refreshToken'] as String?;
      return AuthResponse(user: user, token: token, refreshToken: refreshToken);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<AuthResponse> registerStudent({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      await _dio.post(
        '/auth/register',
        data: {'fullName': fullName, 'email': email, 'password': password},
      );
      // Auto-login to obtain session token
      return await loginStudent(email: email, password: password);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<AuthResponse> loginStaff({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': identifier, 'password': password},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      final token = data['token'] as String;
      final refreshToken = data['refreshToken'] as String?;
      return AuthResponse(user: user, token: token, refreshToken: refreshToken);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      final data = response.data['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data);
    } on DioException {
      return null;
    }
  }

  Future<void> logout({String? refreshToken, String? fcmToken}) async {
    try {
      await _dio.post(
        '/auth/logout',
        data: {
          if (refreshToken != null) 'refreshToken': refreshToken,
          if (fcmToken != null) 'fcmToken': fcmToken,
        },
      );
    } on DioException {
      // Best-effort: local session is cleared regardless.
    }
  }

  AuthException _handleDioError(DioException e) {
    String message = 'Une erreur est survenue lors de la connexion.';
    if (e.response?.data is Map && e.response?.data['message'] != null) {
      message = e.response!.data['message'] as String;
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      message = 'Impossible de contacter le serveur. Vérifiez votre connexion.';
    }
    return AuthException(message: message);
  }
}
