import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Guarda el JWT de la sesión.
abstract interface class TokenStorage {
  Future<String?> read();
  Future<void> save(String token);
  Future<void> clear();
}

/// Implementación cifrada (Keychain en iOS, Keystore en Android).
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage(this._storage);

  static const _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _tokenKey);

  @override
  Future<void> save(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _tokenKey);
}
