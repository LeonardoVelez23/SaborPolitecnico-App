import 'dart:io';

import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/biometric_credential_storage.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/biometric_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/biometric_repository.dart';

class BiometricRepositoryImpl implements BiometricRepository {
  const BiometricRepositoryImpl(this._remote, this._storage);

  final BiometricRemoteDataSource _remote;
  final BiometricCredentialStorage _storage;

  @override
  Future<bool> hasBiometricCredential() async {
    final credential = await _storage.read();
    return credential != null && credential.isNotEmpty;
  }

  @override
  Future<Result<void>> enableBiometric() async {
    try {
      final credential = await _remote.enableBiometric(device: _deviceName());
      await _storage.save(credential);
      return const Success(null);
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<AuthSession>> loginWithBiometric() async {
    final credential = await _storage.read();
    if (credential == null || credential.isEmpty) {
      return Failed(AppFailure(MessageCode.biometricRevoked));
    }
    try {
      final response = await _remote.loginWithBiometric(credential);
      await _storage.save(response.credential);
      return Success(response.login.toEntity());
    } on UnauthorizedException {
      // Revocada, vencida o ya usada: no sirve más en este teléfono.
      await _storage.clear();
      return Failed(AppFailure(MessageCode.biometricRevoked));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<void>> disableBiometric() async {
    final credential = await _storage.read();
    await _storage.clear();
    if (credential == null || credential.isEmpty) return const Success(null);
    // Se borra del teléfono aunque el servidor no responda: sin la
    // credencial nadie puede usarla, y en el servidor vence sola.
    try {
      await _remote.disableBiometric(credential);
    } on AppException {
      // Ignorado a propósito.
    }
    return const Success(null);
  }

  @override
  Future<bool> isBiometricOfferDeclined() => _storage.readOfferDeclined();

  @override
  Future<void> setBiometricOfferDeclined(bool declined) =>
      _storage.saveOfferDeclined(declined);

  static String _deviceName() =>
      Platform.isIOS ? 'iPhone' : (Platform.isAndroid ? 'Android' : 'Otro');
}
