import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sabor_politecnico/core/push/catalog_sync.dart';

/// Recarga el catálogo en segundo plano sin mostrar avisos al usuario:
/// - al recibir un mensaje FCM silencioso `{tipo: 'catalogo', sucursal_id}`
///   para la sucursal actual;
/// - al volver la app a primer plano (`AppLifecycleState.resumed`).
class CatalogAutoRefresh extends StatefulWidget {
  const CatalogAutoRefresh({
    required this.catalogSync,
    required this.currentBranchId,
    required this.onCatalogPush,
    required this.onResume,
    required this.child,
    super.key,
  });

  final CatalogSync catalogSync;
  final int? Function() currentBranchId;
  final VoidCallback onCatalogPush;
  final VoidCallback onResume;
  final Widget child;

  @override
  State<CatalogAutoRefresh> createState() => _CatalogAutoRefreshState();
}

class _CatalogAutoRefreshState extends State<CatalogAutoRefresh>
    with WidgetsBindingObserver {
  StreamSubscription<int>? _updates;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updates = widget.catalogSync.updates.listen(_onCatalogUpdate);
  }

  void _onCatalogUpdate(int branchId) {
    if (!mounted) return;
    if (branchId == widget.currentBranchId()) {
      widget.onCatalogPush();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.onResume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_updates?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
