class AppConfig {
  static const String appName = 'CampusEats';
  static const String _productionApiBaseUrl =
      'https://campuseats-rt8k.onrender.com/api';

  static String get apiBaseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    return _productionApiBaseUrl;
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
