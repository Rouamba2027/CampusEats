class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({this.message = 'Erreur serveur', this.statusCode});
}

class CacheException implements Exception {
  final String message;

  const CacheException({this.message = 'Erreur cache'});
}

class AuthException implements Exception {
  final String message;

  const AuthException({this.message = 'Erreur authentification'});
}
