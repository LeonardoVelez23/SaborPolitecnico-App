import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/legal/data/models/legal_document_model.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';

abstract interface class LegalRemoteDataSource {
  Future<LegalDocument> getDocument(LegalDocumentType type);

  /// Versión vigente de los textos legales (`GET /legal`).
  Future<String> getVersion();

  /// Documento ya guardado en caché local, si existe.
  Future<LegalDocument?> getCachedDocument(LegalDocumentType type);
}

class LegalRemoteDataSourceImpl implements LegalRemoteDataSource {
  const LegalRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<LegalDocument> getDocument(LegalDocumentType type) async =>
      LegalDocumentModel.fromJson(
        await _client.get('legal/${type.name}', requiresAuth: false),
      );

  @override
  Future<String> getVersion() async {
    final data = await _client.get('legal', requiresAuth: false);
    if (data case {'version': final String version} when version.isNotEmpty) {
      return version;
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  @override
  Future<LegalDocument?> getCachedDocument(LegalDocumentType type) async {
    final data = await _client.readCached('legal/${type.name}');
    if (data == null) return null;
    try {
      return LegalDocumentModel.fromJson(data);
    } on AppException {
      return null;
    }
  }
}
