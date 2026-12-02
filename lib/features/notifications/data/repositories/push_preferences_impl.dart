import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';

/// [PushPreferences] sobre [KeyValueStore].
class PushPreferencesImpl implements PushPreferences {
  const PushPreferencesImpl(this._store);

  static const _pushEnabledKey = 'pref_push_enabled';
  static const _pushPromptedKey = 'pref_push_prompted';

  final KeyValueStore _store;

  @override
  Future<bool> readEnabled() async =>
      await _store.read(_pushEnabledKey) != 'false';

  @override
  Future<void> saveEnabled({required bool enabled}) =>
      _store.write(_pushEnabledKey, '$enabled');

  @override
  Future<bool> readPrompted() async =>
      await _store.read(_pushPromptedKey) == 'true';

  @override
  Future<void> savePrompted() => _store.write(_pushPromptedKey, 'true');
}
