import 'package:sabor_politecnico/core/config/key_value_store.dart';

/// Preferencia local de la última sucursal suscrita al topic FCM del catálogo.
abstract interface class CatalogTopicPreferences {
  /// Última sucursal suscrita al topic `sucursal_<id>` (para dar de baja
  /// la anterior aunque la app se haya reiniciado).
  Future<int?> readCatalogTopicBranchId();
  Future<void> saveCatalogTopicBranchId(int branchId);
}

/// Implementación sobre [KeyValueStore].
class StoreCatalogTopicPreferences implements CatalogTopicPreferences {
  const StoreCatalogTopicPreferences(this._store);

  static const _catalogTopicBranchKey = 'pref_catalog_topic_branch_id';

  final KeyValueStore _store;

  @override
  Future<int?> readCatalogTopicBranchId() async =>
      int.tryParse(await _store.read(_catalogTopicBranchKey) ?? '');

  @override
  Future<void> saveCatalogTopicBranchId(int branchId) =>
      _store.write(_catalogTopicBranchKey, '$branchId');
}
