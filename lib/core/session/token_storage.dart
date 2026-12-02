import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Guarda el JWT de la sesión y el momento en que la app pasó a segundo plano
/// (para cerrar la sesión por inactividad al volver). Al abrir la app se borra.
abstract interface class TokenStorage {
  Future<String?> read();
  Future<void> save(String token);

  /// Borra el token y el último uso.
  Future<void> clear();

  Future<DateTime?> readLastActive();
  Future<void> saveLastActive(DateTime time);
}

/// Implementación cifrada (Keychain en iOS, Keystore en Android).
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage(this._storage);

  static const _tokenKey = 'auth_token';
  static const _lastActiveKey = 'auth_last_active';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _tokenKey);

  @override
  Future<void> save(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _lastActiveKey);
  }

  @override
  Future<DateTime?> readLastActive() async {
    final value = await _storage.read(key: _lastActiveKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  @override
  Future<void> saveLastActive(DateTime time) => _storage.write(
    key: _lastActiveKey,
    value: time.toUtc().toIso8601String(),
  );
}
