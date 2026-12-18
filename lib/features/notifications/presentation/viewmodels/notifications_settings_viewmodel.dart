import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/platform/app_settings_opener.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_registrar.dart';

class NotificationsSettingsState extends Equatable {
  const NotificationsSettingsState({
    this.loaded = false,
    this.enabled = true,
    this.permission = PushPermission.notDetermined,
    this.busy = false,
  });

  final bool loaded;

  /// Preferencia del cliente.
  final bool enabled;

  /// Permiso del sistema.
  final PushPermission permission;
  final bool busy;

  /// Los avisos llegan: el cliente los quiere y el sistema los permite.
  bool get active => enabled && permission == PushPermission.granted;

  /// El cliente los quiere pero el sistema los bloquea: hay que ir a los
  /// ajustes del teléfono.
  bool get blockedBySystem => enabled && permission == PushPermission.denied;

  NotificationsSettingsState copyWith({
    bool? loaded,
    bool? enabled,
    PushPermission? permission,
    bool? busy,
  }) => NotificationsSettingsState(
    loaded: loaded ?? this.loaded,
    enabled: enabled ?? this.enabled,
    permission: permission ?? this.permission,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [loaded, enabled, permission, busy];
}

/// Interruptor de avisos de Perfil (RF-47; en el personal, RF-102).
class NotificationsSettingsViewModel extends Cubit<NotificationsSettingsState> {
  NotificationsSettingsViewModel(this._push, this._settingsOpener)
    : super(const NotificationsSettingsState());

  final PushSettings _push;
  final AppSettingsOpener _settingsOpener;

  /// Lee la preferencia y el permiso (también al volver de los ajustes).
  Future<void> load() async {
    final enabled = await _push.isEnabled();
    final permission = await _push.permission();
    if (isClosed) return;
    emit(
      state.copyWith(loaded: true, enabled: enabled, permission: permission),
    );
  }

  Future<void> setEnabled({required bool enabled}) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    if (enabled) {
      final permission = await _push.enable();
      // El sistema ya no muestra su diálogo: se activa en los ajustes.
      if (permission == PushPermission.denied) {
        await _settingsOpener.openAppSettings();
      }
      if (isClosed) return;
      emit(state.copyWith(enabled: true, permission: permission, busy: false));
    } else {
      await _push.disable();
      if (isClosed) return;
      emit(state.copyWith(enabled: false, busy: false));
    }
  }

  Future<void> openSettings() => _settingsOpener.openAppSettings();
}
