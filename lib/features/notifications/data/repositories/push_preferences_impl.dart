import 'package:sabor_politecnico/core/config/app_preferences.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';

/// [PushPreferences] sobre las preferencias locales de la app.
class PushPreferencesImpl implements PushPreferences {
  const PushPreferencesImpl(this._preferences);

  final AppPreferences _preferences;

  @override
  Future<bool> readEnabled() => _preferences.readPushEnabled();

  @override
  Future<void> saveEnabled({required bool enabled}) =>
      _preferences.savePushEnabled(enabled: enabled);

  @override
  Future<bool> readPrompted() => _preferences.readPushPrompted();

  @override
  Future<void> savePrompted() => _preferences.savePushPrompted();
}
