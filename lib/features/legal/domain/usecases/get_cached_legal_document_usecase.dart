import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/repositories/legal_repository.dart';

/// Lee el texto legal ya guardado en caché local (sin red) para mostrarlo de
/// inmediato mientras se revalida la versión vigente.
class GetCachedLegalDocumentUseCase {
  const GetCachedLegalDocumentUseCase(this._repository);

  final LegalRepository _repository;

  Future<LegalDocument?> call(LegalDocumentType type) =>
      _repository.getCachedDocument(type);
}
