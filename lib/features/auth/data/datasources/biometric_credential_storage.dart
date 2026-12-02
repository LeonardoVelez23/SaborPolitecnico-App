import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Credencial del ingreso con huella (`<id>.<secreto>`), cifrada en el
/// Keystore (Android) o el Keychain (iOS). Sobrevive al cierre de sesión:
/// es justamente lo que permite volver a entrar con la huella.
///
/// También recuerda si en este teléfono se respondió "Ahora no" a la
/// oferta de activarlo, para no volver a preguntar.
abstract interface class BiometricCredentialStorage {
  Future<String?> read();
  Future<void> save(String credential);
  Future<void> clear();

  Future<bool> readOfferDeclined();
  Future<void> saveOfferDeclined(bool declined);
}

class SecureBiometricCredentialStorage implements BiometricCredentialStorage {
  SecureBiometricCredentialStorage(this._storage);

  static const _key = 'biometric_credential';
  static const _declinedKey = 'biometric_offer_declined';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> save(String credential) =>
      _storage.write(key: _key, value: credential);

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on Exception {
      // Nada que borrar.
    }
  }

  @override
  Future<bool> readOfferDeclined() async {
    try {
      return await _storage.read(key: _declinedKey) == 'true';
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> saveOfferDeclined(bool declined) async {
    try {
      if (declined) {
        await _storage.write(key: _declinedKey, value: 'true');
      } else {
        await _storage.delete(key: _declinedKey);
      }
    } on Exception {
      // Si no se guarda, a lo sumo se vuelve a preguntar.
    }
  }
}
