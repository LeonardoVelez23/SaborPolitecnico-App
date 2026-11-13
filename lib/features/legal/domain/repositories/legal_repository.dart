import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';

abstract interface class LegalRepository {
  Future<Result<LegalDocument>> getDocument(LegalDocumentType type);
}
