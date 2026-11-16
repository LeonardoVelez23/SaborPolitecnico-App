import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

class BiometricSettingsState extends Equatable {
  const BiometricSettingsState({
    this.loading = true,
    this.available = false,
    this.enabled = false,
    this.busy = false,
    this.error,
    this.changed = 0,
  });

  final bool loading;

  /// El teléfono tiene huella o rostro configurados.
  final bool available;

  /// El ingreso con huella está activado en este teléfono.
  final bool enabled;

  /// Activando o desactivando.
  final bool busy;
  final Failure? error;

  /// Aumenta en cada cambio exitoso (para avisar en la vista).
  final int changed;

  BiometricSettingsState copyWith({
    bool? loading,
    bool? available,
    bool? enabled,
    bool? busy,
    Failure? Function()? error,
    int? changed,
  }) => BiometricSettingsState(
    loading: loading ?? this.loading,
    available: available ?? this.available,
    enabled: enabled ?? this.enabled,
    busy: busy ?? this.busy,
    error: error != null ? error() : this.error,
    changed: changed ?? this.changed,
  );

  @override
  List<Object?> get props => [
    loading,
    available,
    enabled,
    busy,
    error,
    changed,
  ];
}
