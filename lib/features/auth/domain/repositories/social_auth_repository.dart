import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';

/// Ingreso con Google (RF-49 a RF-51, RN-33). La identidad la da Firebase;
/// la sesión de la app es siempre el JWT del backend.
abstract interface class SocialAuthRepository {
  /// Proveedores que se ofrecen en este teléfono.
  List<SocialProvider> get providers;

  /// Abre el proveedor y pregunta al backend (`POST auth/social`).
  Future<Result<SocialLoginOutcome>> signIn(SocialProvider provider);

  /// Crea la cuenta con la identidad del proveedor (RF-50).
  Future<Result<AuthSession>> completeRegistration(SocialRegistration data);

  /// Vincula la identidad a la cuenta existente con su contraseña (RF-51).
  Future<Result<AuthSession>> link(String password);

  /// Proveedores vinculados a la cuenta de la sesión (Perfil).
  Future<Result<LinkedProviders>> linkedProviders();

  /// Desvincula [provider]. Si la cuenta no tiene contraseña, vuelve a
  /// pedir el proveedor para tener un token reciente (RN-33); si el usuario
  /// lo cancela devuelve `Success(false)`.
  Future<Result<bool>> unlink(
    SocialProvider provider, {
    required bool hasPassword,
  });

  /// Cierra la sesión del proveedor y de Firebase. Nunca falla.
  Future<void> signOut();
}
