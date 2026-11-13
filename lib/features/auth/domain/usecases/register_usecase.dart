import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

/// Registra un cliente (RF-01): valida los datos y exige aceptar los
/// términos y la política de datos vigentes (LOPDP).
class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(Registration data) async {
    final clean = Registration(
      identificacion: data.identificacion.trim(),
      nombres: data.nombres.trim(),
      apellidos: data.apellidos.trim(),
      correo: data.correo.trim().toLowerCase(),
      telefono: _optional(data.telefono),
      tipoCliente: data.tipoCliente,
      contrasenia: data.contrasenia,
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
        Validators.email(clean.correo) ??
        Validators.optionalPhone(clean.telefono) ??
        (clean.tipoCliente == null ? MessageCode.chooseClientType : null) ??
        Validators.password(clean.contrasenia) ??
        (clean.aceptaTerminos && clean.versionLegal != null
            ? null
            : MessageCode.mustAcceptTerms);

    if (error != null) return Failed(ValidationFailure(error));
    return _repository.register(clean);
  }

  static String? _optional(String? value) {
    final v = value?.trim();
    return (v == null || v.isEmpty) ? null : v;
  }
}
