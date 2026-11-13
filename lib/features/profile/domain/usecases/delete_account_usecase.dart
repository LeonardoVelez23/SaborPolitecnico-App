import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/privacy_repository.dart';

/// Elimina la cuenta del cliente (LOPDP; exigido por Google Play y App
/// Store). El servidor anonimiza los datos y conserva los pedidos.
class DeleteAccountUseCase {
  const DeleteAccountUseCase(this._repository);

  final PrivacyRepository _repository;

  Future<Result<void>> call(String password) async {
    if (password.isEmpty) {
      return const Failed(
        ValidationFailure('Ingresa tu contraseña para confirmar.'),
      );
    }
    return _repository.deleteAccount(password);
  }
}
