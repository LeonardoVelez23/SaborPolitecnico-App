import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_state.dart';

/// Perfil → Ingresar con huella o rostro.
class BiometricSettingsViewModel extends Cubit<BiometricSettingsState> {
  BiometricSettingsViewModel(this._status, this._setBiometric)
    : super(const BiometricSettingsState());

  final GetBiometricStatusUseCase _status;
  final SetBiometricLoginUseCase _setBiometric;

  Future<void> load() async {
    final status = await _status();
    if (isClosed) return;
    emit(
      state.copyWith(
        loading: false,
        available: status.available,
        enabled: status.enabled,
      ),
    );
  }

  /// [reason] es el texto del diálogo de la huella.
  Future<void> setEnabled(bool enabled, {required String reason}) async {
    if (state.busy || !state.available) return;
    emit(state.copyWith(busy: true, error: () => null));
    final result = await _setBiometric(enabled: enabled, reason: reason);
    if (isClosed) return;
    emit(switch (result) {
      Success() => state.copyWith(
        busy: false,
        enabled: enabled,
        changed: state.changed + 1,
      ),
      Failed(:final failure) => state.copyWith(
        busy: false,
        // Cancelar la huella no es un error.
        error: () =>
            failure.code == MessageCode.biometricCancelled ? null : failure,
      ),
    });
  }
}
