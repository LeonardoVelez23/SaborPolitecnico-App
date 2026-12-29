import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';

/// Avanza o cancela un pedido (RF-17, RF-19, RN-40), solo si el rol puede.
class ChangeOrderStatusUseCase {
  const ChangeOrderStatusUseCase(this._repository);

  final StaffRepository _repository;

  Future<Result<void>> call(
    StaffOrder order,
    StaffOrderStatus to,
    StaffActor actor, {
    String? pickupCode,
    bool withoutCode = false,
  }) async {
    final allowed = to == StaffOrderStatus.cancelado
        ? StaffRules.canCancel(order, actor.role)
        : StaffRules.nextStatuses(order, actor.role).contains(to);
    if (!allowed) {
      return Failed(ForbiddenFailure(MessageCode.orderChangeNotAllowed));
    }
    // En domicilio, PUT /pedidos/:id solo permite entrega sin código del admin.
    if (order.isDelivery &&
        to == StaffOrderStatus.entregado &&
        (!withoutCode ||
            !StaffRules.canDeliverDeliveryWithoutCode(order, actor.role))) {
      return Failed(ForbiddenFailure(MessageCode.orderChangeNotAllowed));
    }
    // Un pedido en línea no se entrega sin el código del cliente (RF-98).
    final needsCode = StaffRules.requiresPickupCode(order, to);
    if (needsCode && withoutCode && !actor.role.canDeliverWithoutCode) {
      return Failed(ForbiddenFailure(MessageCode.orderChangeNotAllowed));
    }
    if (needsCode && !withoutCode && !StaffRules.isPickupCode(pickupCode)) {
      return Failed(ValidationFailure(MessageCode.pickupCodeRequired));
    }
    return _repository.updateOrder(
      order.id,
      StaffRules.changesFor(
        order,
        to,
        actor,
        pickupCode: pickupCode,
        withoutCode: withoutCode,
      ),
    );
  }
}
