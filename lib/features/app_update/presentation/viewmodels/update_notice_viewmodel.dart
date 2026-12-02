import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/remote_settings.dart';
import 'package:sabor_politecnico/features/app_update/domain/repositories/update_preferences.dart';

/// Aviso de actualización recomendada (RF-52): se muestra hasta que el
/// cliente lo cierra, una vez por cada versión recomendada.
class UpdateNoticeViewModel extends Cubit<bool> {
  UpdateNoticeViewModel(this._config, this._preferences) : super(false);

  final AppConfig _config;
  final UpdatePreferences _preferences;

  Future<void> load() async {
    if (_config.update != UpdateRequirement.recommended) return;
    final dismissed = await _preferences.readDismissedRecommendedBuild();
    if (!isClosed) emit(dismissed != _config.settings.recommendedBuild);
  }

  Future<void> dismiss() async {
    emit(false);
    await _preferences.saveDismissedRecommendedBuild(
      _config.settings.recommendedBuild,
    );
  }
}
