import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';

class DioClient {
  final Dio dio;
  final TokenStorage tokenStorage;

  // Client sans intercepteur, utilisé uniquement pour renouveler la session.
  final Dio _refreshDio;

  // Renouvellement en cours : toutes les requêtes en échec 401 attendent le même.
  Future<String?>? _refreshInFlight;

  DioClient({
    required this.tokenStorage,
    String? baseUrl,
    HttpClientAdapter? httpClientAdapter,
  })  : dio = Dio(_options(baseUrl)),
        _refreshDio = Dio(_options(baseUrl)) {
    if (httpClientAdapter != null) {
      dio.httpClientAdapter = httpClientAdapter;
      _refreshDio.httpClientAdapter = httpClientAdapter;
    }
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: _onError,
      ),
    );
  }

  static BaseOptions _options(String? baseUrl) => BaseOptions(
        baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      );

  static bool _isAuthRoute(String path) =>
      path.contains('/auth/login') ||
      path.contains('/auth/register') ||
      path.contains('/auth/refresh') ||
      path.contains('/auth/logout');

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final expired = error.response?.statusCode == 401 &&
        !_isAuthRoute(request.path) &&
        request.extra['retried'] != true;
    if (!expired) {
      handler.next(error);
      return;
    }

    // Un autre appel a peut-être déjà renouvelé le jeton pendant que celui-ci était en vol.
    final sent = request.headers['Authorization'];
    final current = await tokenStorage.getToken();
    final String? token;
    if (current != null && current.isNotEmpty && sent != 'Bearer $current') {
      token = current;
    } else {
      token = await _refreshAccessToken();
    }

    if (token == null) {
      handler.next(error);
      return;
    }

    request.extra['retried'] = true;
    request.headers['Authorization'] = 'Bearer $token';
    try {
      handler.resolve(await dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _refreshAccessToken() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;
    final future = _doRefresh().whenComplete(() => _refreshInFlight = null);
    _refreshInFlight = future;
    return future;
  }

  Future<String?> _doRefresh() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await tokenStorage.clear();
      return null;
    }
    try {
      final response = await _refreshDio.post<dynamic>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = (response.data as Map)['data'] as Map;
      final token = data['token'] as String;
      await tokenStorage.saveTokens(
        token: token,
        refreshToken: data['refreshToken'] as String?,
      );
      return token;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 400) {
        // Session définitivement invalide : l'utilisateur doit se reconnecter.
        await tokenStorage.clear();
      }
      // Erreur réseau : on garde la session pour réessayer plus tard.
      return null;
    } catch (_) {
      return null;
    }
  }
}
