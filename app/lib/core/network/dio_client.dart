import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';

class DioClient {
  final Dio dio;
  final TokenStorage tokenStorage;
  void Function()? onUnauthenticated;
  Future<String?>? _refreshFuture;

  DioClient({required this.tokenStorage, String? baseUrl})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          final statusCode = error.response?.statusCode;
          final path = error.requestOptions.path;
          final isAuthEndpoint = path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/refresh');
          final alreadyRetried = error.requestOptions.extra['_retried'] == true;

          if (statusCode == 401 && !isAuthEndpoint && !alreadyRetried) {
            final newToken = await _refreshToken();
            if (newToken != null && newToken.isNotEmpty) {
              final opts = error.requestOptions;
              opts.extra['_retried'] = true;
              opts.headers['Authorization'] = 'Bearer $newToken';
              try {
                final response = await dio.fetch(opts);
                return handler.resolve(response);
              } on DioException catch (e) {
                return handler.next(e);
              }
            }
          }

          if (statusCode == 401 && !isAuthEndpoint) {
            await tokenStorage.clear();
            onUnauthenticated?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<String?> _refreshToken() {
    _refreshFuture ??= _doRefreshToken().whenComplete(() {
      _refreshFuture = null;
    });
    return _refreshFuture!;
  }

  Future<String?> _doRefreshToken() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final refreshDio = Dio(BaseOptions(baseUrl: dio.options.baseUrl));
      refreshDio.httpClientAdapter = dio.httpClientAdapter;
      final response = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      final newToken = data['token'] as String?;
      final newRefreshToken = data['refreshToken'] as String?;
      final user = data['user'] as Map<String, dynamic>?;
      final role =
          (user?['role'] as String?) ?? (await tokenStorage.getRole()) ?? '';
      final userId =
          (user?['id'] as String?) ?? (await tokenStorage.getUserId()) ?? '';
      if (newToken == null || newToken.isEmpty) return null;
      await tokenStorage.saveSession(
        token: newToken,
        role: role,
        userId: userId,
        refreshToken: newRefreshToken,
      );
      return newToken;
    } catch (_) {
      return null;
    }
  }
}
