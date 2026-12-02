/// Preferencia local del aviso de actualización recomendada (RF-52).
abstract interface class UpdatePreferences {
  /// Última compilación recomendada cuyo aviso se cerró (0: ninguna).
  Future<int> readDismissedRecommendedBuild();
  Future<void> saveDismissedRecommendedBuild(int build);
}
