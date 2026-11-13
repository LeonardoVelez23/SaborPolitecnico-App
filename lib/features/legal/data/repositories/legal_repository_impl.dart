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
  Future<Result<LegalDocument>> getDocument(LegalDocumentType type) async {
    try {
      return Success(await _remote.getDocument(type));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
