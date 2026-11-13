import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_state.dart';

/// Recuperación de contraseña con código OTP (RF-05).
class RecoverPasswordViewModel extends Cubit<RecoverPasswordState> {
  RecoverPasswordViewModel(this._requestReset, this._resetPassword)
    : super(const RecoverPasswordState());

  final RequestPasswordResetUseCase _requestReset;
  final ResetPasswordUseCase _resetPassword;

  static const codeSentMessage =
      'Si el correo está registrado, te enviamos un código de 6 dígitos. '
      'Vence en 15 minutos.';

  Future<void> requestCode(String email) async {
    if (state.isLoading) return;
    emit(_loading());
    final result = await _requestReset(email);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            step: RecoverStep.code,
            email: email.trim().toLowerCase(),
            isLoading: false,
            infoMessage: () => codeSentMessage,
          ),
        );
      case Failed(:final failure):
        emit(_error(failure.message));
    }
  }

  /// Pide otro código al mismo correo (el anterior deja de servir).
  Future<void> resendCode() => requestCode(state.email);

  Future<void> resetPassword({
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (state.isLoading) return;
    emit(_loading());
    final result = await _resetPassword(
      email: state.email,
      otp: otp,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            step: RecoverStep.done,
            isLoading: false,
            infoMessage: () => null,
          ),
        );
      case Failed(:final failure):
        emit(_error(failure.message));
    }
  }

  /// Vuelve a pedir el correo (p. ej. si lo escribió mal).
  void changeEmail() => emit(const RecoverPasswordState());

  RecoverPasswordState _loading() => state.copyWith(
    isLoading: true,
    errorMessage: () => null,
    infoMessage: () => null,
  );

  RecoverPasswordState _error(String message) =>
      state.copyWith(isLoading: false, errorMessage: () => message);
}
