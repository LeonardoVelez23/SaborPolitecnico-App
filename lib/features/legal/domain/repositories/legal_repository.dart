import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';

abstract interface class LegalRepository {
  Future<Result<LegalDocument>> getDocument(LegalDocumentType type);

  /// Versión vigente de los textos legales (`GET /legal`).
  Future<Result<String>> getVersion();

  /// Documento guardado en caché local, si existe, para mostrarlo al instante
  /// antes de revalidar la versión vigente.
  Future<LegalDocument?> getCachedDocument(LegalDocumentType type);
}
