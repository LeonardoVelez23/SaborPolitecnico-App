import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_rules.dart';

/// Cobro en caja (RF-21, RF-59): registra el pago aprobado o aprueba el que
/// estaba pendiente o rechazado. Con tarjeta o transferencia pide la
/// referencia (RN-14).
class ChargeOrderUseCase {
  ChargeOrderUseCase(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final StaffRepository _repository;
  final DateTime Function() _now;

  Future<Result<void>> call(
    StaffOrder order,
    StaffActor actor, {
    required StaffPaymentMethod method,
    String? reference,
  }) async {
    if (!StaffRules.canCharge(order, actor.role)) {
      return Failed(ForbiddenFailure(MessageCode.orderChangeNotAllowed));
    }
    final ref = reference?.trim();
    final cleanRef = ref == null || ref.isEmpty ? null : ref;
    if (StaffRules.referenceRequired(method) && cleanRef == null) {
      return Failed(ValidationFailure(MessageCode.paymentReferenceRequired));
    }
    if (order.payment case final payment?) {
      return _repository.approvePayment(
        payment: payment,
        method: method,
        reference: cleanRef,
      );
    }
    return _repository.registerPayment(
      order: order,
      method: method,
      reference: cleanRef,
      at: _now(),
    );
  }
}
