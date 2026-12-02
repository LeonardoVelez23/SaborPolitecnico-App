import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/legal_version_source.dart';

/// Versión vigente de los textos legales que se acepta al registrarse.
class GetLegalVersionUseCase {
  const GetLegalVersionUseCase(this._source);

  final LegalVersionSource _source;

  Future<Result<String>> call() => _source.getVersion();
}
