import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/features/app_update/domain/repositories/update_preferences.dart';

/// [UpdatePreferences] sobre [KeyValueStore].
class UpdatePreferencesImpl implements UpdatePreferences {
  const UpdatePreferencesImpl(this._store);

  static const _dismissedUpdateKey = 'pref_dismissed_recommended_build';

  final KeyValueStore _store;

  @override
  Future<int> readDismissedRecommendedBuild() async =>
      int.tryParse(await _store.read(_dismissedUpdateKey) ?? '') ?? 0;

  @override
  Future<void> saveDismissedRecommendedBuild(int build) =>
      _store.write(_dismissedUpdateKey, '$build');
}
