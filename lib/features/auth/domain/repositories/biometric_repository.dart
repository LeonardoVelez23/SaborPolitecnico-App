import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';

/// Ingreso biométrico (huella o rostro) en este dispositivo.
abstract interface class BiometricRepository {
  /// Este teléfono tiene activado el ingreso con huella o rostro.
  Future<bool> hasBiometricCredential();

  /// Activa el ingreso con huella en este teléfono (requiere sesión).
  Future<Result<void>> enableBiometric();

  /// Inicia sesión con la credencial del teléfono (la huella ya se verificó).
  /// Si el servidor la rechaza, se borra del teléfono.
  Future<Result<AuthSession>> loginWithBiometric();

  /// Desactiva el ingreso con huella en este teléfono: borra la credencial
  /// y la revoca en el servidor (si el servidor falla, igual se borra).
  Future<Result<void>> disableBiometric();

  /// En este teléfono se respondió "Ahora no" a activar la huella.
  Future<bool> isBiometricOfferDeclined();

  Future<void> setBiometricOfferDeclined(bool declined);
}
