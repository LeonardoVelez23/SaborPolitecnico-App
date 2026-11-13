import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

/// Versión vigente de los textos legales que se acepta al registrarse.
class GetLegalVersionUseCase {
  const GetLegalVersionUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<String>> call() => _repository.getLegalVersion();
}
