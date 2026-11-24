import 'dart:io';

import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/biometric_credential_storage.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._biometricStorage);

  final AuthRemoteDataSource _remote;
  final BiometricCredentialStorage _biometricStorage;

  @override
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
  }) => _guard(() async {
    final response = await _remote.login(
      identifier: identifier,
      password: password,
    );
    return response.toEntity();
  });

  @override
  Future<Result<void>> register(Registration data) =>
      _guard(() => _remote.register(data));

  @override
  Future<Result<String>> getLegalVersion() => _guard(_remote.getLegalVersion);

  @override
  Future<Result<void>> requestPasswordReset(String email) =>
      _guard(() => _remote.requestPasswordReset(email));

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) => _guard(
    () =>
        _remote.resetPassword(email: email, otp: otp, newPassword: newPassword),
  );

  @override
  Future<bool> hasBiometricCredential() async {
    final credential = await _biometricStorage.read();
    return credential != null && credential.isNotEmpty;
  }

  @override
  Future<Result<void>> enableBiometric() => _guard(() async {
    final credential = await _remote.enableBiometric(device: _deviceName());
    await _biometricStorage.save(credential);
  });

  @override
  Future<Result<AuthSession>> loginWithBiometric() async {
    final credential = await _biometricStorage.read();
    if (credential == null || credential.isEmpty) {
      return Failed(AppFailure(MessageCode.biometricRevoked));
    }
    try {
      final response = await _remote.loginWithBiometric(credential);
      await _biometricStorage.save(response.credential);
      return Success(response.login.toEntity());
    } on UnauthorizedException {
      // Revocada, vencida o ya usada: no sirve más en este teléfono.
      await _biometricStorage.clear();
      return Failed(AppFailure(MessageCode.biometricRevoked));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<void>> disableBiometric() async {
    final credential = await _biometricStorage.read();
    await _biometricStorage.clear();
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
  Future<bool> isBiometricOfferDeclined() =>
      _biometricStorage.readOfferDeclined();

  @override
  Future<void> setBiometricOfferDeclined(bool declined) =>
      _biometricStorage.saveOfferDeclined(declined);

  static String _deviceName() =>
      Platform.isIOS ? 'iPhone' : (Platform.isAndroid ? 'Android' : 'Otro');

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
