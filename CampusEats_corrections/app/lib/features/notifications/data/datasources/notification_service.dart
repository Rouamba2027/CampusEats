import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../core/network/dio_client.dart';

/// Notifications push (Firebase Cloud Messaging) : « votre commande est prête ».
///
/// Firebase n'est utilisé que pour les notifications. Si Firebase n'est pas configuré
/// (fichier google-services.json absent), l'application fonctionne normalement sans notifications.
class NotificationService {
  final DioClient dioClient;

  NotificationService({required this.dioClient});

  bool _initialized = false;
  String? _pendingOrderId;
  void Function(String orderId)? _openOrder;
  void Function()? _reloadOrders;

  /// Relie les notifications à la navigation et au rechargement des commandes.
  void bindNavigation({
    required void Function(String orderId) openOrder,
    required void Function() reloadOrders,
  }) {
    _openOrder = openOrder;
    _reloadOrders = reloadOrders;
    final pending = _pendingOrderId;
    if (pending != null) {
      _pendingOrderId = null;
      openOrder(pending);
    }
  }

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp();
      await FirebaseMessaging.instance.requestPermission();

      // Application ouverte : on recharge simplement les commandes.
      FirebaseMessaging.onMessage.listen((message) {
        log('Notification reçue: ${message.notification?.title}');
        if (message.data['type'] == 'order_ready') {
          _reloadOrders?.call();
        }
      });

      // Appui sur la notification (application en arrière-plan ou fermée).
      FirebaseMessaging.onMessageOpenedApp.listen(_handleOpened);
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _handleOpened(initial);

      FirebaseMessaging.instance.onTokenRefresh.listen(registerDeviceToken);
      _initialized = true;
    } catch (e) {
      log('FCM non configuré: $e');
    }
  }

  void _handleOpened(RemoteMessage message) {
    final orderId = message.data['orderId'];
    if (message.data['type'] != 'order_ready' || orderId is! String) return;
    final open = _openOrder;
    if (open == null) {
      _pendingOrderId = orderId;
    } else {
      open(orderId);
    }
  }

  /// Envoie le jeton de l'appareil au serveur (à appeler quand un étudiant est connecté).
  Future<void> registerDeviceToken([String? knownToken]) async {
    if (!_initialized) return;
    try {
      final token = knownToken ?? await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await dioClient.dio.post<dynamic>('/auth/fcm-token', data: {'token': token});
    } catch (e) {
      log('Enregistrement du jeton FCM impossible: $e');
    }
  }

  Future<String?> getToken() async {
    if (!_initialized) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }
}
