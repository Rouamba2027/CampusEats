import 'dart:io';

import 'package:flutter/foundation.dart';

class AppConfig {
  static const String appName = 'CampusEats';

  static String get apiBaseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kIsWeb) return 'http://localhost:3000/api';
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:3000/api';
    return 'http://localhost:3000/api';
  }

  static String resolveImageUrl(String imageUrl) {
    if (imageUrl.isEmpty) return imageUrl;
    final uri = Uri.tryParse(imageUrl);
    if (uri == null || uri.hasScheme) return imageUrl;
    return Uri.parse(apiBaseUrl).resolve(imageUrl).toString();
  }

  static const String currency = 'FCFA';
  static const int orderCancellationDeadlineMinutes = 60;
  static const String orderNumberPrefix = 'CE';
}
