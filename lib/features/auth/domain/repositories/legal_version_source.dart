import 'package:sabor_politecnico/core/utils/result.dart';

/// Fuente de la versión vigente de los textos legales para el registro.
abstract interface class LegalVersionSource {
  Future<Result<String>> getVersion();
}
