import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/data/datasources/legal_remote_datasource.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/repositories/legal_repository.dart';

class LegalRepositoryImpl implements LegalRepository {
  const LegalRepositoryImpl(this._remote);

  final LegalRemoteDataSource _remote;

  @override
  Future<LegalDocument?> getCachedDocument(LegalDocumentType type) =>
      _remote.getCachedDocument(type);

  @override
  Future<Result<String>> getVersion() async {
    try {
      return Success(await _remote.getVersion());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<LegalDocument>> getDocument(LegalDocumentType type) async {
    try {
      final cached = await _remote.getCachedDocument(type);
      if (cached != null) {
        try {
          final version = await _remote.getVersion();
          if (version == cached.version) {
            return Success(cached);
          }
        } on NetworkException {
          // Sin red: se mantiene el documento ya guardado en caché.
          return Success(cached);
        }
      }
      return Success(await _remote.getDocument(type));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
