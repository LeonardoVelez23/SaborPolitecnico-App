import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';

/// Resultado de entrar con Google (RF-49 a RF-51).
sealed class SocialLoginOutcome extends Equatable {
  const SocialLoginOutcome();

  @override
  List<Object?> get props => const [];
}

/// El usuario cerró la ventana del proveedor: no es un error.
final class SocialLoginCancelled extends SocialLoginOutcome {
  const SocialLoginCancelled();
}

/// La identidad ya es de un cliente: entra con su sesión.
final class SocialSignedIn extends SocialLoginOutcome {
  const SocialSignedIn(this.session);

  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

/// Nadie tiene esa identidad ni ese correo: hay que completar el registro
/// (RF-50) con los datos que dio el proveedor.
final class SocialNeedsRegistration extends SocialLoginOutcome {
  const SocialNeedsRegistration(this.profile);

  final SocialProfile profile;

  @override
  List<Object?> get props => [profile];
}

/// El correo ya es de un cliente con contraseña: se pide una vez para
/// vincular la cuenta (RF-51).
final class SocialNeedsLink extends SocialLoginOutcome {
  const SocialNeedsLink(this.correo);

  final String correo;

  @override
  List<Object?> get props => [correo];
}

/// Datos del proveedor para precargar el registro (editables).
class SocialProfile extends Equatable {
  const SocialProfile({
    required this.provider,
    this.nombres = '',
    this.apellidos = '',
    this.correo = '',
  });

  final SocialProvider provider;
  final String nombres;
  final String apellidos;
  final String correo;

  @override
  List<Object?> get props => [provider, nombres, apellidos, correo];
}

/// Datos de RF-50 para crear la cuenta con el proveedor (sin contraseña:
/// el correo es el del proveedor).
class SocialRegistration extends Equatable {
  const SocialRegistration({
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.aceptaTerminos,
    required this.versionLegal,
    this.telefono,
  });

  final String identificacion;
  final String nombres;
  final String apellidos;
  final String? telefono;
  final bool aceptaTerminos;
  final String? versionLegal;

  @override
  List<Object?> get props => [
    identificacion,
    nombres,
    apellidos,
    telefono,
    aceptaTerminos,
    versionLegal,
  ];
}

/// Formas de entrar del cliente (Perfil, RF-51).
class LinkedProviders extends Equatable {
  const LinkedProviders({required this.providers, required this.hasPassword});

  final Set<SocialProvider> providers;

  /// Tiene contraseña propia; si no, no puede desvincular el último
  /// proveedor (RN-33).
  final bool hasPassword;

  /// Se puede quitar [provider] sin quedarse sin forma de entrar.
  bool canUnlink(SocialProvider provider) =>
      providers.contains(provider) && (hasPassword || providers.length > 1);

  @override
  List<Object?> get props => [providers, hasPassword];
}
