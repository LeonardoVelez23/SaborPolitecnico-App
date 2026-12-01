import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/privacy_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/privacy_repository.dart';

class PrivacyRepositoryImpl implements PrivacyRepository {
  const PrivacyRepositoryImpl(
    this._remote, [
    this._signIn = const NoopSocialSignIn(),
  ]);

  final PrivacyRemoteDataSource _remote;

  /// Para confirmar con Google cuando la cuenta no tiene contraseña.
  final SocialSignIn _signIn;

  @override
  Future<Result<MyData>> getMyData() => _guard(_remote.getMyData);

  @override
  Future<Result<void>> deleteAccount(String password) =>
      _guard(() => _remote.deleteAccount(password));

  @override
  Future<Result<bool>> deleteAccountReauthenticated() async {
    final provider = _signIn.providers.firstOrNull;
    if (provider == null) {
      return Failed(AppFailure(MessageCode.socialSignInUnavailable));
    }
    final String? idToken;
    try {
      idToken = await _signIn.signIn(provider);
    } on SocialSignInException catch (e) {
      return Failed(
        e.error == SocialSignInError.network
            ? const NetworkFailure('', code: MessageCode.network)
            : AppFailure(MessageCode.socialSignInFailed),
      );
    }
    if (idToken == null) return const Success(false);
    try {
      return await _guard(() async {
        await _remote.deleteAccountWithToken(idToken!);
        return true;
      });
    } finally {
      await _signIn.signOut();
    }
  }

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
