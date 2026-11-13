import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/repositories/legal_repository.dart';

/// Términos y condiciones o política de protección de datos.
class GetLegalDocumentUseCase {
  const GetLegalDocumentUseCase(this._repository);

  final LegalRepository _repository;

  Future<Result<LegalDocument>> call(LegalDocumentType type) =>
      _repository.getDocument(type);
}
