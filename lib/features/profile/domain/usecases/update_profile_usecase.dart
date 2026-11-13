import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/profile_repository.dart';

/// Edita nombres, apellidos, teléfono y tipo de cliente (RF-06).
class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Result<UserProfile>> call(ProfileChanges changes) async {
    final clean = ProfileChanges(
      nombres: changes.nombres.trim(),
      apellidos: changes.apellidos.trim(),
      telefono: changes.telefono.trim(),
      tipoCliente: changes.tipoCliente,
    );
    final error =
        Validators.required(clean.nombres, MessageCode.enterNames) ??
        Validators.required(clean.apellidos, MessageCode.enterSurnames) ??
        Validators.optionalPhone(clean.telefono) ??
        (clean.tipoCliente == null ? MessageCode.chooseClientType : null);
    if (error != null) return Failed(ValidationFailure(error));
    return _repository.updateProfile(clean);
  }
}
