import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';

/// [PushPreferences] sobre [KeyValueStore].
class PushPreferencesImpl implements PushPreferences {
  const PushPreferencesImpl(
    this._store, {
    this.enabledKey = 'pref_push_enabled',
    this.promptedKey = 'pref_push_prompted',
  });

  /// Claves del personal: su preferencia es independiente de la del cliente.
  const PushPreferencesImpl.staff(this._store)
    : enabledKey = 'pref_staff_push_enabled',
      promptedKey = 'pref_staff_push_prompted';

  final String enabledKey;
  final String promptedKey;

  final KeyValueStore _store;

  @override
  Future<bool> readEnabled() async => await _store.read(enabledKey) != 'false';

  @override
  Future<void> saveEnabled({required bool enabled}) =>
      _store.write(enabledKey, '$enabled');

  @override
  Future<bool> readPrompted() async => await _store.read(promptedKey) == 'true';

  @override
  Future<void> savePrompted() => _store.write(promptedKey, 'true');
}
