import 'dart:async';

import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

/// Resultado de intentar cambiar a otra sucursal (RF-39).
enum SwitchBranchOutcome {
  /// Se eligió la sucursal sin vaciar el carrito (estaba vacío o era la misma).
  switched,

  /// El cliente confirmó vaciar el carrito de otra sucursal y se cambió.
  switchedAndClearedCart,

  /// El cliente canceló: se conservan la sucursal actual y el carrito.
  cancelled;

  bool get changed => this != cancelled;
}

/// Regla RF-39: un carrito pertenece a una sola sucursal.
///
/// Decide si cambiar a [target] requiere confirmar el vaciado del carrito
/// (cuando tiene productos de otra sucursal) y ejecuta el vaciado y la
/// selección en orden. El diálogo de confirmación vive en presentación y llega
/// mediante [confirmClearCart].
class SwitchBranchUseCase {
  const SwitchBranchUseCase();

  /// `true` cuando el carrito tiene productos de una sucursal distinta a
  /// [target].
  bool requiresConfirmation({
    required Branch target,
    required int? cartBranchId,
  }) => cartBranchId != null && cartBranchId != target.id;

  Future<SwitchBranchOutcome> call({
    required Branch target,
    required int? cartBranchId,
    required Future<bool> Function() confirmClearCart,
    required FutureOr<void> Function() clearCart,
    required Future<void> Function(Branch branch) selectBranch,
  }) async {
    if (!requiresConfirmation(target: target, cartBranchId: cartBranchId)) {
      await selectBranch(target);
      return SwitchBranchOutcome.switched;
    }
    if (!await confirmClearCart()) {
      return SwitchBranchOutcome.cancelled;
    }
    await clearCart();
    await selectBranch(target);
    return SwitchBranchOutcome.switchedAndClearedCart;
  }
}
