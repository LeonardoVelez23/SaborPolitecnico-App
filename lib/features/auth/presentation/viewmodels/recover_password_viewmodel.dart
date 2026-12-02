import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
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
            codeSent: true,
          ),
        );
      case Failed(:final failure):
        emit(_error(failure));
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
            codeSent: false,
          ),
        );
      case Failed(:final failure):
        emit(_error(failure));
    }
  }

  /// Vuelve a pedir el correo (p. ej. si lo escribió mal).
  void changeEmail() => emit(const RecoverPasswordState());

  RecoverPasswordState _loading() =>
      state.copyWith(isLoading: true, error: () => null, codeSent: false);

  RecoverPasswordState _error(Failure failure) =>
      state.copyWith(isLoading: false, error: () => failure);
}
