import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/privacy_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/privacy_repository.dart';

class PrivacyRepositoryImpl implements PrivacyRepository {
  const PrivacyRepositoryImpl(this._remote);

  final PrivacyRemoteDataSource _remote;

  @override
  Future<Result<MyData>> getMyData() => _guard(_remote.getMyData);

  @override
  Future<Result<void>> deleteAccount(String password) =>
      _guard(() => _remote.deleteAccount(password));

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
