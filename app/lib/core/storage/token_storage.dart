import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _tokenKey = 'auth_token';
  static const _roleKey = 'user_role';
  static const _userIdKey = 'user_id';
  static const _fullNameKey = 'user_full_name';
  static const _emailKey = 'user_email';
  static const _identifierKey = 'user_identifier';

  final FlutterSecureStorage _storage;

  const TokenStorage([this._storage = const FlutterSecureStorage()]);

  Future<void> saveSession({
    required String token,
    required String role,
    required String userId,
    required String fullName,
    required String email,
    String? identifier,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _roleKey, value: role);
    await _storage.write(key: _userIdKey, value: userId);
    await _storage.write(key: _fullNameKey, value: fullName);
    await _storage.write(key: _emailKey, value: email);
    if (identifier == null) {
      await _storage.delete(key: _identifierKey);
    } else {
      await _storage.write(key: _identifierKey, value: identifier);
    }
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);
  Future<String?> getRole() => _storage.read(key: _roleKey);
  Future<String?> getUserId() => _storage.read(key: _userIdKey);
  Future<String?> getFullName() => _storage.read(key: _fullNameKey);
  Future<String?> getEmail() => _storage.read(key: _emailKey);
  Future<String?> getIdentifier() => _storage.read(key: _identifierKey);

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _fullNameKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _identifierKey);
  }
}
