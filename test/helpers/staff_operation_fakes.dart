import 'package:sabor_politecnico/core/alerts/new_order_alert.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/branch_pause_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_catalog_source.dart';

/// Productos de la sucursal en memoria.
class FakeCatalogSource implements StaffCatalogSource {
  Result<List<StaffProduct>> result = const Success([]);
  int calls = 0;

  @override
  Future<Result<List<StaffProduct>>> load(int sucursalId) async {
    calls++;
    return result;
  }
}

/// Anota los cambios de disponibilidad; [result] decide si salen bien.
class FakeCatalogRepository implements StaffCatalogRepository {
  Result<void> result = const Success(null);
  final changes = <(int, bool)>[];

  @override
  Future<Result<void>> setAvailability(
    int productId, {
    required bool available,
  }) async {
    changes.add((productId, available));
    return result;
  }
}

/// Pausa de la sucursal en memoria.
class FakeBranchPauseRepository implements BranchPauseRepository {
  Result<BranchPause> current = const Success(BranchPause.none);
  Result<void> action = const Success(null);
  final paused = <(int, String?)>[];
  int resumed = 0;
  int gets = 0;

  @override
  Future<Result<BranchPause>> get(int sucursalId) async {
    gets++;
    return current;
  }

  @override
  Future<Result<void>> pause(
    int sucursalId,
    int minutes, {
    String? reason,
  }) async {
    paused.add((minutes, reason));
    return action;
  }

  @override
  Future<Result<void>> resume(int sucursalId) async {
    resumed++;
    return action;
  }
}

/// Anota los avisos de pedidos nuevos en vez de sonar.
class FakeNewOrderAlert implements NewOrderAlert {
  final notified = <int>[];
  int permissionRequests = 0;

  @override
  Future<void> ensurePermission() async => permissionRequests++;

  @override
  Future<void> notify(int count) async => notified.add(count);
}
