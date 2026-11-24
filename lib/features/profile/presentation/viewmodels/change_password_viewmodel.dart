import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/change_password_usecases.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_state.dart';

/// Cambiar la contraseña con el código del correo (RF-06).
class ChangePasswordViewModel extends Cubit<ChangePasswordState> {
  ChangePasswordViewModel(this._requestCode, this._changePassword)
    : super(const ChangePasswordState());

  final RequestPasswordCodeUseCase _requestCode;
  final ChangePasswordUseCase _changePassword;

  /// Pide el código. Sin correo (perfil sin cargar) no hace nada: nunca se
  /// envía a un correo vacío.
  Future<void> sendCode(String correo) async {
    if (correo.trim().isEmpty) return;
    final wasSent = state.codeSent;
    emit(
      ChangePasswordState(
        status: wasSent
            ? ChangePasswordStatus.resendingCode
            : ChangePasswordStatus.sendingCode,
      ),
    );
    final result = await _requestCode(correo);
    if (isClosed) return;
    emit(switch (result) {
      Success() => const ChangePasswordState(
        status: ChangePasswordStatus.codeSent,
      ),
      Failed(:final failure) => ChangePasswordState(
        status: wasSent
            ? ChangePasswordStatus.codeSent
            : ChangePasswordStatus.idle,
        error: failure,
      ),
    });
  }

  Future<void> change({
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    emit(const ChangePasswordState(status: ChangePasswordStatus.changing));
    final result = await _changePassword(
      otp: otp,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
    if (isClosed) return;
    emit(switch (result) {
      Success() => const ChangePasswordState(status: ChangePasswordStatus.done),
      Failed(:final failure) => ChangePasswordState(
        status: ChangePasswordStatus.codeSent,
        error: failure,
      ),
    });
  }
}
