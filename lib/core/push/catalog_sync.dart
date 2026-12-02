import 'dart:async';

import 'package:sabor_politecnico/core/push/catalog_topic_preferences.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';

/// Suscripción al topic FCM del catálogo (`sucursal_<id>`) y recepción de
/// avisos silenciosos `{tipo: 'catalogo', sucursal_id: '<id>'}`.
///
/// - Al elegir sucursal suscribe `sucursal_<id>` y da de baja la anterior
///   (recordada entre reinicios para limpiar la suscripción previa).
/// - Al cerrar sesión NO se desuscribe: el catálogo es público.
/// - Emite en [updates] el `sucursal_id` de cada aviso silencioso de catálogo.
class CatalogSync {
  CatalogSync(this._messaging, this._preferences);

  final PushMessaging _messaging;
  final CatalogTopicPreferences _preferences;

  int? _subscribedBranchId;
  Future<void> _queue = Future<void>.value();

  /// Nombre del topic FCM que usa el backend (`services/avisoCatalogoService.js`).
  static String topicFor(int branchId) => 'sucursal_$branchId';

  /// Última sucursal suscrita en esta sesión, si ya se eligió alguna.
  int? get subscribedBranchId => _subscribedBranchId;

  /// `sucursal_id` de cada mensaje silencioso `{tipo: 'catalogo', sucursal_id}`.
  Stream<int> get updates => _messaging.onForegroundMessage
      .where((m) => m.isCatalog)
      .map((m) => m.branchId!);

  /// Cambia la suscripción al topic de [branchId] y da de baja la anterior.
  /// Las llamadas concurrentes se serializan en orden de llegada.
  Future<void> selectBranch(int branchId) {
    final next = _queue.then((_) => _applySelection(branchId));
    _queue = next.catchError((Object _) {});
    return next;
  }

  Future<void> _applySelection(int branchId) async {
    if (_subscribedBranchId == branchId) return;
    final previous =
        _subscribedBranchId ?? await _preferences.readCatalogTopicBranchId();
    if (previous != null && previous != branchId) {
      await _messaging.unsubscribeFromTopic(topicFor(previous));
    }
    await _messaging.subscribeToTopic(topicFor(branchId));
    _subscribedBranchId = branchId;
    await _preferences.saveCatalogTopicBranchId(branchId);
  }
}
