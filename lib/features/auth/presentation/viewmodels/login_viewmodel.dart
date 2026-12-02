import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';

class LoginViewModel extends Cubit<LoginState> {
  LoginViewModel(
    this._login,
    this._session,
    this._biometricStatus,
    this._biometricLogin,
  ) : super(const LoginState());

  final LoginUseCase _login;
  final SessionController _session;
  final GetBiometricStatusUseCase _biometricStatus;
  final LoginWithBiometricUseCase _biometricLogin;

  /// Quita el error anterior cuando el usuario corrige lo escrito.
  void clearError() {
    if (state.error == null || state.isLoading) return;
    emit(state.copyWith(status: LoginStatus.initial, error: () => null));
  }

  /// Revisa si se ofrece el ingreso con huella o rostro.
  Future<void> loadBiometric() async {
    final status = await _biometricStatus();
    if (!isClosed) {
      emit(
        state.copyWith(
          biometricEnabled: status.available && status.enabled,
          biometricFace: status.face,
        ),
      );
    }
  }

  Future<void> submit({
    required String identifier,
    required String password,
  }) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: LoginStatus.loading, error: () => null));
    await _finish(await _login(identifier: identifier, password: password));
  }

  /// Ingreso con huella o rostro. [reason] es el texto del diálogo.
  Future<void> submitBiometric({required String reason}) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: LoginStatus.loading, error: () => null));
    final result = await _biometricLogin(reason: reason);
    if (result case Failed(:final failure)) {
      if (failure.code == MessageCode.biometricCancelled) {
        if (!isClosed) emit(state.copyWith(status: LoginStatus.initial));
        return;
      }
      if (failure.code == MessageCode.biometricRevoked && !isClosed) {
        emit(state.copyWith(biometricEnabled: false));
      }
    }
    await _finish(result);
  }

  Future<void> _finish(Result<AuthSession> result) async {
    switch (result) {
      case Success(:final value):
        // Al iniciar la sesión, el router lleva al cliente al menú y al
        // personal a las pantallas de su rol.
        await _session.start(value.token, user: value.user.toSessionUser());
        if (!isClosed) emit(state.copyWith(status: LoginStatus.success));
      case Failed(:final failure):
        if (!isClosed) {
          emit(
            state.copyWith(status: LoginStatus.failure, error: () => failure),
          );
        }
    }
  }
}
