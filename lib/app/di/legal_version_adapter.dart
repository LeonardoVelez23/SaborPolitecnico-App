import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/legal_version_source.dart';
import 'package:sabor_politecnico/features/legal/domain/repositories/legal_repository.dart';

/// Une el feature `legal` con el registro de `auth`: un feature no importa
/// al otro, así que la app los conecta aquí.
class LegalVersionForAuth implements LegalVersionSource {
  const LegalVersionForAuth(this._legal);

  final LegalRepository _legal;

  @override
  Future<Result<String>> getVersion() => _legal.getVersion();
}
