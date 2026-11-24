import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

class BiometricSettingsState extends Equatable {
  const BiometricSettingsState({
    this.loading = true,
    this.available = false,
    this.busy = false,
    this.error,
    this.resets = 0,
  });

  final bool loading;

  /// El teléfono tiene huella o rostro configurados.
  final bool available;

  /// Restableciendo.
  final bool busy;
  final Failure? error;

  /// Aumenta en cada restablecimiento exitoso (para avisar en la vista).
  final int resets;

  BiometricSettingsState copyWith({
    bool? loading,
    bool? available,
    bool? busy,
    Failure? Function()? error,
    int? resets,
  }) => BiometricSettingsState(
    loading: loading ?? this.loading,
    available: available ?? this.available,
    busy: busy ?? this.busy,
    error: error != null ? error() : this.error,
    resets: resets ?? this.resets,
  );

  @override
  List<Object?> get props => [loading, available, busy, error, resets];
}
