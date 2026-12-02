import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/social_auth_repository.dart';

/// Entrar con Google (RF-49): la sesión, completar el registro (RF-50) o
/// vincular la cuenta (RF-51). Solo clientes: el personal usa su contraseña.
class SocialLoginUseCase {
  const SocialLoginUseCase(this._repository);

  final SocialAuthRepository _repository;

  List<SocialProvider> get providers => _repository.providers;

  Future<Result<SocialLoginOutcome>> call(SocialProvider provider) =>
      _repository.signIn(provider);

  /// Se abandonó el registro o el vínculo: se cierra el proveedor.
  Future<void> abandon() => _repository.signOut();
}

/// Completa el registro con el proveedor (RF-50): mismas reglas que el
/// registro con contraseña (RF-01), sin correo ni contraseña.
class CompleteSocialRegistrationUseCase {
  const CompleteSocialRegistrationUseCase(this._repository);

  final SocialAuthRepository _repository;

  Future<Result<AuthSession>> call(SocialRegistration data) async {
    final telefono = data.telefono?.trim();
    final clean = SocialRegistration(
      identificacion: data.identificacion.trim(),
      nombres: data.nombres.trim(),
      apellidos: data.apellidos.trim(),
      telefono: (telefono == null || telefono.isEmpty) ? null : telefono,
      aceptaTerminos: data.aceptaTerminos,
      versionLegal: data.versionLegal,
    );
    final error =
        Validators.required(
          clean.identificacion,
          MessageCode.enterIdentification,
        ) ??
        Validators.required(clean.nombres, MessageCode.enterNames) ??
        Validators.required(clean.apellidos, MessageCode.enterSurnames) ??
        Validators.optionalPhone(clean.telefono) ??
        (clean.aceptaTerminos && clean.versionLegal != null
            ? null
            : MessageCode.mustAcceptTerms);
    if (error != null) return Failed(ValidationFailure(error));
    return _repository.completeRegistration(clean);
  }
}

/// Vincula Google a la cuenta que ya existe con ese correo (RF-51).
class LinkSocialAccountUseCase {
  const LinkSocialAccountUseCase(this._repository);

  final SocialAuthRepository _repository;

  Future<Result<AuthSession>> call(String password) async {
    if (password.isEmpty) {
      return Failed(ValidationFailure(MessageCode.enterLoginPassword));
    }
    return _repository.link(password);
  }
}

/// Proveedores vinculados y desvincular (Perfil, RF-51, RN-33).
class ManageLinkedProvidersUseCase {
  const ManageLinkedProvidersUseCase(this._repository);

  final SocialAuthRepository _repository;

  Future<Result<LinkedProviders>> load() => _repository.linkedProviders();

  /// `Success(false)` si el usuario canceló la confirmación del proveedor.
  Future<Result<bool>> unlink(
    SocialProvider provider,
    LinkedProviders current,
  ) => _repository.unlink(provider, hasPassword: current.hasPassword);
}
