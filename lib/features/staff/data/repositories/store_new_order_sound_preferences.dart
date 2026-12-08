import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/new_order_sound_preferences.dart';

/// Guarda el interruptor en el teléfono ([KeyValueStore]); sin valor, activado.
class StoreNewOrderSoundPreferences implements NewOrderSoundPreferences {
  const StoreNewOrderSoundPreferences(this._store);

  static const _key = 'pref_new_order_sound';

  final KeyValueStore _store;

  @override
  Future<bool> isEnabled() async => await _store.read(_key) != 'off';

  @override
  Future<void> setEnabled({required bool enabled}) =>
      _store.write(_key, enabled ? 'on' : 'off');
}
