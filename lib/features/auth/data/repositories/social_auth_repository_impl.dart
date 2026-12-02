import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/datasources/social_auth_remote_datasource.dart';
import 'package:sabor_politecnico/features/auth/data/models/login_response_model.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/social_auth_repository.dart';

class SocialAuthRepositoryImpl implements SocialAuthRepository {
  SocialAuthRepositoryImpl(this._remote, this._signIn);

  final SocialAuthRemoteDataSource _remote;
  final SocialSignIn _signIn;

  @override
  List<SocialProvider> get providers => _signIn.providers;

  @override
  Future<Result<SocialLoginOutcome>> signIn(SocialProvider provider) async {
    final String? idToken;
    try {
      idToken = await _signIn.signIn(provider);
    } on SocialSignInException catch (e) {
      return Failed(_providerFailure(e.error));
    }
    if (idToken == null) return const Success(SocialLoginCancelled());

    try {
      final response = await _remote.login(idToken);
      final SocialLoginOutcome outcome = switch (response) {
        SocialLoginSession(:final login) => SocialSignedIn(login.toEntity()),
        SocialLoginRegister(:final nombres, :final apellidos, :final correo) =>
          SocialNeedsRegistration(
            SocialProfile(
              provider: provider,
              nombres: nombres,
              apellidos: apellidos,
              correo: correo,
            ),
          ),
        SocialLoginLink(:final correo) => SocialNeedsLink(correo),
      };
      // Con la sesión de la app ya no hace falta la de Firebase.
      if (outcome is SocialSignedIn) await _signIn.signOut();
      return Success(outcome);
    } on AppException catch (e) {
      await _signIn.signOut();
      return Failed(_failure(e));
    }
  }

  @override
  Future<Result<AuthSession>> completeRegistration(SocialRegistration data) =>
      _withToken((token) => _remote.register(token, data));

  @override
  Future<Result<AuthSession>> link(String password) =>
      _withToken((token) => _remote.link(token, password));

  @override
  Future<Result<LinkedProviders>> linkedProviders() async {
    try {
      return Success(await _remote.linkedProviders());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<bool>> unlink(
    SocialProvider provider, {
    required bool hasPassword,
  }) async {
    // RN-33: sin contraseña, el servidor pide un token de menos de 5 min.
    // Si el dato de la app estaba viejo, responde 401
    // `reautenticacion_requerida` y se reintenta una vez con Google.
    var reauthenticate = !hasPassword;
    while (true) {
      String? idToken;
      if (reauthenticate) {
        try {
          idToken = await _signIn.signIn(provider);
        } on SocialSignInException catch (e) {
          return Failed(_providerFailure(e.error));
        }
        if (idToken == null) return const Success(false);
      }
      try {
        await _remote.unlink(provider, idToken: idToken);
        return const Success(true);
      } on AppException catch (e) {
        if (e is ServerException &&
            e.apiCode == _reauthRequired &&
            !reauthenticate) {
          reauthenticate = true;
          continue;
        }
        return Failed(_failure(e));
      } finally {
        if (idToken != null) await _signIn.signOut();
      }
    }
  }

  @override
  Future<void> signOut() => _signIn.signOut();

  /// Registro y vínculo usan el token vigente de quien entró con el
  /// proveedor; si ya no hay (p. ej. la app se reinició), se pide entrar
  /// otra vez.
  Future<Result<AuthSession>> _withToken(
    Future<LoginResponseModel> Function(String token) call,
  ) async {
    final token = await _signIn.currentIdToken();
    if (token == null || token.isEmpty) {
      return Failed(AppFailure(MessageCode.socialSessionLost));
    }
    try {
      final response = await call(token);
      // Con la sesión de la app ya no hace falta la de Firebase.
      await _signIn.signOut();
      return Success(response.toEntity());
    } on AppException catch (e) {
      return Failed(_failure(e));
    }
  }

  static const _reauthRequired = 'reautenticacion_requerida';

  /// 503 `social_no_disponible`: Firebase sin configurar en el servidor.
  static Failure _failure(AppException e) =>
      e is ServerException && e.apiCode == 'social_no_disponible'
      ? AppFailure(MessageCode.socialSignInUnavailable)
      : e.toFailure();

  static Failure _providerFailure(SocialSignInError error) => switch (error) {
    SocialSignInError.network => const NetworkFailure(
      '',
      code: MessageCode.network,
    ),
    SocialSignInError.unavailable => AppFailure(
      MessageCode.socialSignInUnavailable,
    ),
    SocialSignInError.failed => AppFailure(MessageCode.socialSignInFailed),
  };
}
