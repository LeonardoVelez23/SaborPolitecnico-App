import 'dart:async';

import 'package:sabor_politecnico/app/coordinators/reorder_usecase.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/pickup.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_schedule_status.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/core/push/catalog_sync.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/google_review_links.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/switch_branch_usecase.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';

/// Coordina reglas y efectos que cruzan varios features del cliente
/// (`branches`, `cart`, `menu`, `orders`, `notifications`, `crash`) sin que
/// los features se importen entre sí ni el router contenga lógica de negocio.
class ClientCoordinator {
  const ClientCoordinator({
    required this._switchBranch,
    required this._reorder,
    required this.catalogSync,
    required this._crashReporter,
    required this.pushNotifications,
  });

  final SwitchBranchUseCase _switchBranch;
  final ReorderUseCase _reorder;
  final CatalogSync catalogSync;
  final CrashReporter _crashReporter;
  final PushNotifications pushNotifications;

  /// Elige [branch] aplicando RF-39 mediante [SwitchBranchUseCase].
  /// Devuelve `true` si la sucursal quedó seleccionada; `false` si se canceló.
  Future<bool> chooseBranch({
    required Branch branch,
    required BranchViewModel branches,
    required CartViewModel cart,
    required Future<bool> Function() confirmClearCart,
  }) async {
    final outcome = await _switchBranch(
      target: branch,
      cartBranchId: cart.state.cart.sucursalId,
      confirmClearCart: confirmClearCart,
      clearCart: cart.clear,
      selectBranch: branches.select,
    );
    return outcome.changed;
  }

  /// «Pedir de nuevo»: llena el carrito con los productos de [order] según el
  /// menú vigente de su sucursal. Si el carrito es de otra sucursal pide
  /// confirmar ([confirmClearCart]) y lo reemplaza. Devuelve `Success(true)`
  /// si quedó listo, `Success(false)` si el cliente no quiso y `Failed` si no
  /// se pudo (sin red, nada disponible).
  Future<Result<bool>> reorder({
    required Order order,
    required BranchViewModel branches,
    required CartViewModel cart,
    required Future<bool> Function() confirmClearCart,
  }) async {
    final planned = await _reorder(order);
    if (planned case Failed(:final failure)) return Failed(failure);
    final plan = (planned as Success<ReorderPlan>).value;
    final cartBranch = cart.state.cart.sucursalId;
    final replace = cartBranch != null && cartBranch != plan.branchId;
    if (replace && !await confirmClearCart()) return const Success(false);
    cart.applyReorder(plan.items, plan.notice, replace: replace);
    unawaited(branches.selectById(plan.branchId));
    return const Success(true);
  }

  /// Horario y tiempo estimado de una sucursal cargada, para la hora de
  /// retiro del carrito (sin restricción si no se conoce).
  PickupInfo pickupInfo(BranchViewModel branches, int branchId) {
    final branch = branches.state.branches
        .where((b) => b.id == branchId)
        .firstOrNull;
    if (branch == null) return const PickupInfo();
    final schedule = branch.horario;
    final now = DateTime.now();
    return PickupInfo(
      pausedUntil: branch.isPausedAt(now) ? branch.pausadaHasta : null,
      estimatedMinutes: branch.estimatedMinutes,
      hasDelivery: branch.hasDelivery,
      isOpenNow: branchScheduleStatus(branch).isOpen,
      isOpenAt: schedule == null
          ? null
          : (moment) => evaluateBranchSchedule(
              schedule,
              fallbackOpen: true,
              now: moment,
            ).isOpen,
    );
  }

  /// Un carrito guardado (quizá desde otro teléfono) manda: el menú muestra
  /// la sucursal de sus productos (RF-39).
  void followCart({
    required CartViewModel cart,
    required BranchViewModel branches,
  }) {
    final cartBranch = cart.state.cart.sucursalId;
    if (cartBranch != null && branches.state.status == BranchStatus.ready) {
      unawaited(branches.selectById(cartBranch));
    }
  }

  /// Efectos al cambiar la sucursal activa: topic FCM `sucursal_<id>` y clave
  /// técnica para reportes de fallos.
  void onBranchSelected(int branchId) {
    unawaited(catalogSync.selectBranch(branchId));
    unawaited(_crashReporter.setKey(CrashKeys.branch, branchId));
  }

  /// Tras crear un pedido: recarga Mis pedidos y, si corresponde, ofrece
  /// activar los avisos push (una sola vez, sin encimarse con ubicación ni
  /// huella).
  void onOrderPlaced({
    required OrdersViewModel orders,
    required Future<void> Function(PushNotifications push) askPushPermission,
  }) {
    unawaited(orders.load());
    unawaited(askPushPermission(pushNotifications));
  }

  /// Aviso FCM silencioso del catálogo: recarga menú y sucursales sin avisos.
  void onCatalogPush({
    required MenuViewModel menu,
    required BranchViewModel branches,
  }) {
    unawaited(menu.reloadSilently(force: true));
    unawaited(branches.load(silent: true));
  }

  /// Al volver la app a primer plano: revalida sucursales y menú.
  void onAppResumed({
    required MenuViewModel menu,
    required BranchViewModel branches,
  }) {
    unawaited(branches.load(silent: true));
    unawaited(menu.reloadSilently());
  }

  /// Antes de ofrecer la huella: espera a que carguen las sucursales y se
  /// responda el permiso de ubicación para no encimar dos diálogos (UX-26).
  Future<void> beforeBiometricOffer(BranchViewModel branches) async {
    if (branches.state.status == BranchStatus.loading) {
      await branches.stream
          .firstWhere((s) => s.status != BranchStatus.loading)
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () => branches.state,
          );
    }
    await Future<void>.delayed(Duration.zero);
  }

  /// Etiqueta «Restaurante · Sucursal» de una sucursal cargada para el carrito.
  String? branchDisplayName(BranchViewModel branches, int branchId) {
    final branch = branches.state.branches
        .where((b) => b.id == branchId)
        .firstOrNull;
    return branch == null
        ? null
        : '${branch.restauranteNombre} · ${branch.nombre}';
  }

  /// Formulario de reseña de Google de una sucursal cargada; `null` si no
  /// existe o no tiene identificador de Google (RF-88).
  Uri? reviewWriteUri(BranchViewModel branches, int branchId) {
    final branch = branches.state.branches
        .where((b) => b.id == branchId)
        .firstOrNull;
    return branch == null ? null : googleReviewWriteUri(branch.googlePlaceId);
  }

  /// Con el JWT aún válido: el servidor deja de avisar a este teléfono (RF-47).
  Future<void> signOutPush() => pushNotifications.signOut();
}
