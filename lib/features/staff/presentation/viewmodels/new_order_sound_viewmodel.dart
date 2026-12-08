import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/new_order_sound_preferences.dart';

class NewOrderSoundState extends Equatable {
  const NewOrderSoundState({this.enabled = true, this.loaded = false});

  final bool enabled;

  /// Ya se leyó la preferencia guardada en el teléfono.
  final bool loaded;

  @override
  List<Object?> get props => [enabled, loaded];
}

/// Interruptor «Sonido de pedidos nuevos» del Perfil del personal (RF-101).
class NewOrderSoundViewModel extends Cubit<NewOrderSoundState> {
  NewOrderSoundViewModel(this._preferences) : super(const NewOrderSoundState());

  final NewOrderSoundPreferences _preferences;

  Future<void> load() async {
    final enabled = await _preferences.isEnabled();
    if (!isClosed) emit(NewOrderSoundState(enabled: enabled, loaded: true));
  }

  Future<void> setEnabled({required bool enabled}) async {
    emit(NewOrderSoundState(enabled: enabled, loaded: true));
    await _preferences.setEnabled(enabled: enabled);
  }
}
