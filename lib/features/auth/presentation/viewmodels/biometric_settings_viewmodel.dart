import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/biometric_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_state.dart';

/// Perfil → Restablecer huella o rostro.
class BiometricSettingsViewModel extends Cubit<BiometricSettingsState> {
  BiometricSettingsViewModel(this._status, this._reset)
    : super(const BiometricSettingsState());

  final GetBiometricStatusUseCase _status;
  final ResetBiometricUseCase _reset;

  Future<void> load() async {
    final status = await _status();
    if (isClosed) return;
    emit(state.copyWith(loading: false, available: status.available));
  }

  Future<void> reset() async {
    if (state.busy || !state.available) return;
    emit(state.copyWith(busy: true, error: () => null));
    final result = await _reset();
    if (isClosed) return;
    emit(switch (result) {
      Success() => state.copyWith(busy: false, resets: state.resets + 1),
      Failed(:final failure) => state.copyWith(
        busy: false,
        error: () => failure,
      ),
    });
  }
}
