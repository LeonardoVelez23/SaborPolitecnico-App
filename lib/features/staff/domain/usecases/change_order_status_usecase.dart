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
    StaffActor actor,
  ) async {
    final allowed = to == StaffOrderStatus.cancelado
        ? StaffRules.canCancel(order, actor.role)
        : StaffRules.nextStatuses(order, actor.role).contains(to);
    if (!allowed) {
      return Failed(ForbiddenFailure(MessageCode.orderChangeNotAllowed));
    }
    return _repository.updateOrder(
      order.id,
      StaffRules.changesFor(order, to, actor),
    );
  }
}
