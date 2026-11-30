import 'dart:convert';
import 'dart:typed_data';

import 'package:campuseats/core/network/dio_client.dart';
import 'package:campuseats/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

class TestAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;
  TestAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Map<String, dynamic> data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue('');
  });

  group('DioClient', () {
    late MockTokenStorage storage;
    late DioClient client;
    late List<RequestOptions> requests;
    late bool unauthenticatedCalled;

    setUp(() {
      storage = MockTokenStorage();
      requests = [];
      unauthenticatedCalled = false;
      var currentToken = 'old-token';
      when(() => storage.getToken()).thenAnswer((_) async => currentToken);
      when(() => storage.getRefreshToken())
          .thenAnswer((_) async => 'refresh-token');
      when(() => storage.getRole()).thenAnswer((_) async => 'student');
      when(() => storage.getUserId()).thenAnswer((_) async => 'u1');
      when(() => storage.saveSession(
            token: any(named: 'token'),
            role: any(named: 'role'),
            userId: any(named: 'userId'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((invocation) async {
        currentToken = invocation.namedArguments[#token] as String;
      });
      when(() => storage.clear()).thenAnswer((_) async {
        currentToken = '';
      });

      client = DioClient(tokenStorage: storage, baseUrl: 'http://test/api');
      client.onUnauthenticated = () => unauthenticatedCalled = true;
    });

    test('retries 401 with refreshed token', () async {
      client.dio.httpClientAdapter = TestAdapter((options) async {
        requests.add(options);
        if (options.path == '/orders/mine') {
          if (options.headers['Authorization'] == 'Bearer old-token') {
            return jsonBody({'message': 'Unauthorized'}, 401);
          }
          return jsonBody({'success': true, 'data': []}, 200);
        }
        if (options.path == '/auth/refresh') {
          return jsonBody({
            'success': true,
            'data': {
              'token': 'new-token',
              'refreshToken': 'new-refresh',
              'user': {'id': 'u1', 'role': 'student'}
            }
          }, 200);
        }
        return jsonBody({'message': 'Not found'}, 404);
      });

      final response = await client.dio.get('/orders/mine');

      expect(response.statusCode, 200);
      expect(requests.where((r) => r.path == '/orders/mine').length, 2);
      expect(requests.any((r) => r.path == '/auth/refresh'), isTrue);
      verify(() => storage.saveSession(
            token: 'new-token',
            role: 'student',
            userId: 'u1',
            refreshToken: 'new-refresh',
          )).called(1);
      expect(unauthenticatedCalled, isFalse);
    });

    test('clears session and calls onUnauthenticated when refresh fails',
        () async {
      client.dio.httpClientAdapter = TestAdapter((options) async {
        requests.add(options);
        if (options.path == '/orders/mine') {
          return jsonBody({'message': 'Unauthorized'}, 401);
        }
        if (options.path == '/auth/refresh') {
          return jsonBody({'message': 'Invalid'}, 401);
        }
        return jsonBody({'message': 'Not found'}, 404);
      });

      await expectLater(
        client.dio.get('/orders/mine'),
        throwsA(isA<DioException>()),
      );

      verify(() => storage.clear()).called(1);
      expect(unauthenticatedCalled, isTrue);
    });

    test('does not attempt refresh for auth login 401', () async {
      client.dio.httpClientAdapter = TestAdapter((options) async {
        requests.add(options);
        if (options.path == '/auth/login') {
          return jsonBody({'message': 'Invalid credentials'}, 401);
        }
        return jsonBody({'message': 'Not found'}, 404);
      });

      await expectLater(
        client.dio
            .post('/auth/login', data: {'email': 'a@b.com', 'password': 'x'}),
        throwsA(isA<DioException>()),
      );

      expect(requests.any((r) => r.path == '/auth/refresh'), isFalse);
      verifyNever(() => storage.clear());
      expect(unauthenticatedCalled, isFalse);
    });
  });
}
