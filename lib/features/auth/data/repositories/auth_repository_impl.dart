import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _remote.login(
        identifier: identifier,
        password: password,
      );
      return Success(response.toEntity());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
