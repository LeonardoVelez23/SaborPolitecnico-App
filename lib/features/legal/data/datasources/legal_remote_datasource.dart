import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/legal/data/models/legal_document_model.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';

abstract interface class LegalRemoteDataSource {
  Future<LegalDocument> getDocument(LegalDocumentType type);
}

class LegalRemoteDataSourceImpl implements LegalRemoteDataSource {
  const LegalRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<LegalDocument> getDocument(LegalDocumentType type) async =>
      LegalDocumentModel.fromJson(
        await _client.get('legal/${type.name}', requiresAuth: false),
      );
}
