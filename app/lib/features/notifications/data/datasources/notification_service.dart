import 'dart:async';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  bool _initialized = false;
  String? _currentToken;
  StreamSubscription<String>? _tokenRefreshSub;

  Dio? _dio;
  bool _isAuthenticated = false;

  void configure({required Dio dio}) {
    _dio = dio;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp();
      await FirebaseMessaging.instance.requestPermission();
      _currentToken = await FirebaseMessaging.instance.getToken();
      if (_currentToken != null) {
        log('FCM token: $_currentToken');
      }
      FirebaseMessaging.onMessage.listen((message) {
        log('Notification reçue: ${message.notification?.title}');
      });
      _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((
        token,
      ) async {
        final previous = _currentToken;
        _currentToken = token;
        if (_isAuthenticated) {
          if (previous != null && previous != token) {
            await _removeToken(previous);
          }
          await _registerToken(token);
        }
      });
      _initialized = true;
    } catch (e) {
      log('FCM non configuré: $e');
    }
  }

  Future<String?> getToken() async {
    try {
      _currentToken ??= await FirebaseMessaging.instance.getToken();
      return _currentToken;
    } catch (_) {
      return null;
    }
  }

  Future<void> syncTokenWithBackend() async {
    _isAuthenticated = true;
    final token = await getToken();
    if (token == null) return;
    await _registerToken(token);
  }

  Future<void> unregisterToken() async {
    _isAuthenticated = false;
    final token = _currentToken ?? await getToken();
    if (token == null) return;
    await _removeToken(token);
  }

  Future<void> _registerToken(String token) async {
    final dio = _dio;
    if (dio == null) return;
    try {
      await dio.post('/auth/fcm-token', data: {'fcmToken': token});
    } catch (e) {
      log('Impossible d\'enregistrer le token FCM: $e');
    }
  }

  Future<void> _removeToken(String token) async {
    final dio = _dio;
    if (dio == null) return;
    try {
      await dio.delete('/auth/fcm-token', data: {'fcmToken': token});
    } catch (e) {
      log('Impossible de supprimer le token FCM: $e');
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
  }
}
