import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<Result<AuthSession>> login({
    required String identifier,
    required String password,
  }) => _guard(() async {
    final response = await _remote.login(
      identifier: identifier,
      password: password,
    );
    return response.toEntity();
  });

  @override
  Future<Result<void>> register(Registration data) =>
      _guard(() => _remote.register(data));

  @override
  Future<Result<String>> getLegalVersion() => _guard(_remote.getLegalVersion);

  @override
  Future<Result<void>> requestPasswordReset(String email) =>
      _guard(() => _remote.requestPasswordReset(email));

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) => _guard(
    () =>
        _remote.resetPassword(email: email, otp: otp, newPassword: newPassword),
  );

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
