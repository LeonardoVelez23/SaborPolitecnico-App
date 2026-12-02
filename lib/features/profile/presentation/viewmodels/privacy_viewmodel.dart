import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/delete_account_usecase.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/get_my_data_usecase.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_state.dart';

/// Privacidad y datos: ver/descargar mis datos y eliminar la cuenta.
class PrivacyViewModel extends Cubit<PrivacyState> {
  PrivacyViewModel(
    this._getMyData,
    this._deleteAccount,
    this._session, {
    this._onAccountDeleted,
  }) : super(const PrivacyState());

  final GetMyDataUseCase _getMyData;
  final DeleteAccountUseCase _deleteAccount;
  final SessionController _session;

  /// Limpieza del dispositivo tras eliminar la cuenta (p. ej. el token de
  /// notificaciones); la arma la inyección de dependencias.
  final Future<void> Function()? _onAccountDeleted;

  Future<void> load() async {
    emit(state.copyWith(status: PrivacyStatus.loading, error: () => null));
    final result = await _getMyData();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => state.copyWith(
        status: PrivacyStatus.ready,
        data: () => value,
      ),
      Failed(:final failure) => state.copyWith(
        status: PrivacyStatus.failure,
        error: () => failure,
      ),
    });
  }

  /// Limpia el error del diálogo de eliminar al volver a abrirlo.
  void resetDelete() => emit(
    state.copyWith(deleteStatus: DeleteStatus.idle, deleteError: () => null),
  );

  Future<void> deleteAccount(String password) async {
    if (state.isDeleting) return;
    emit(
      state.copyWith(
        deleteStatus: DeleteStatus.deleting,
        deleteError: () => null,
      ),
    );
    await _finishDelete(await _deleteAccount(password));
  }

  /// Sin contraseña propia: confirmar volviendo a entrar con Google.
  Future<void> deleteAccountWithProvider() async {
    if (state.isDeleting) return;
    emit(
      state.copyWith(
        deleteStatus: DeleteStatus.deleting,
        deleteError: () => null,
      ),
    );
    final result = await _deleteAccount.withProvider();
    if (isClosed) return;
    if (result case Success(value: false)) {
      // Cerró la ventana de Google: no es un error.
      emit(state.copyWith(deleteStatus: DeleteStatus.idle));
      return;
    }
    await _finishDelete(result);
  }

  Future<void> _finishDelete(Result<Object?> result) async {
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(state.copyWith(deleteStatus: DeleteStatus.deleted));
        await _onAccountDeleted?.call();
        // Sin cuenta no hay sesión: el router vuelve al login.
        await _session.end();
      case Failed(:final failure):
        emit(
          state.copyWith(
            deleteStatus: DeleteStatus.failure,
            deleteError: () => failure,
          ),
        );
    }
  }
}
