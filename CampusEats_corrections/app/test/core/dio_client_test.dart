import 'dart:convert';
import 'dart:typed_data';

import 'package:campuseats/core/network/dio_client.dart';
import 'package:campuseats/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryTokenStorage implements TokenStorage {
  String? token;
  String? refresh;
  String? role;
  String? userId;

  _MemoryTokenStorage({this.token, this.refresh});

  @override
  Future<void> saveSession({
    required String token,
    required String role,
    required String userId,
    String? refreshToken,
  }) async {
    this.token = token;
    this.role = role;
    this.userId = userId;
    if (refreshToken != null) refresh = refreshToken;
  }

  @override
  Future<void> saveTokens({required String token, String? refreshToken}) async {
    this.token = token;
    if (refreshToken != null) refresh = refreshToken;
  }

  @override
  Future<String?> getToken() async => token;

  @override
  Future<String?> getRefreshToken() async => refresh;

  @override
  Future<String?> getRole() async => role;

  @override
  Future<String?> getUserId() async => userId;

  @override
  Future<void> clear() async {
    token = null;
    refresh = null;
    role = null;
    userId = null;
  }
}

class _FakeAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) onRequest;

  _FakeAdapter(this.onRequest);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      onRequest(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late _MemoryTokenStorage storage;
  late int refreshCalls;
  late bool refreshAccepted;

  DioClient buildClient() {
    refreshCalls = 0;
    return DioClient(
      tokenStorage: storage,
      baseUrl: 'http://localhost/api',
      httpClientAdapter: _FakeAdapter((options) async {
        if (options.path == '/auth/refresh') {
          refreshCalls++;
          if (!refreshAccepted) {
            return _json(401, {'success': false, 'message': 'expirée'});
          }
          return _json(200, {
            'success': true,
            'data': {'token': 'fresh', 'refreshToken': 'r2'},
          });
        }
        if (options.path == '/auth/login') {
          return _json(401, {'success': false, 'message': 'Identifiants invalides.'});
        }
        if (options.headers['Authorization'] == 'Bearer fresh') {
          return _json(200, {'success': true, 'data': <dynamic>[]});
        }
        return _json(401, {'success': false, 'message': 'Token expiré'});
      }),
    );
  }

  setUp(() {
    storage = _MemoryTokenStorage(token: 'expired', refresh: 'r1');
    refreshAccepted = true;
  });

  test('renouvelle le jeton et rejoue la requête après un 401', () async {
    final client = buildClient();

    final response = await client.dio.get<dynamic>('/orders/mine');

    expect(response.statusCode, 200);
    expect(storage.token, 'fresh');
    expect(storage.refresh, 'r2');
    expect(refreshCalls, 1);
  });

  test('un seul renouvellement pour plusieurs requêtes simultanées', () async {
    final client = buildClient();

    final responses = await Future.wait([
      client.dio.get<dynamic>('/orders/mine'),
      client.dio.get<dynamic>('/menus'),
      client.dio.get<dynamic>('/dishes'),
    ]);

    expect(responses.map((r) => r.statusCode), [200, 200, 200]);
    expect(refreshCalls, 1);
  });

  test('efface la session si le renouvellement est refusé', () async {
    refreshAccepted = false;
    final client = buildClient();

    await expectLater(
      client.dio.get<dynamic>('/orders/mine'),
      throwsA(isA<DioException>()),
    );

    expect(storage.token, isNull);
    expect(storage.refresh, isNull);
  });

  test('ne tente pas de renouveler la session après un échec de connexion', () async {
    final client = buildClient();

    await expectLater(
      client.dio.post<dynamic>('/auth/login', data: {'email': 'a@b.co', 'password': 'x'}),
      throwsA(isA<DioException>()),
    );

    expect(refreshCalls, 0);
    expect(storage.token, 'expired');
  });
}
