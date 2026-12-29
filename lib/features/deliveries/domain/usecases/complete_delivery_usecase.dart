import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/delivery_rules.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';

/// Entrega un pedido al cliente validando el código de 4 dígitos y, si no
/// estaba pagado, confirmando el cobro en efectivo (`cobro_efectivo: true`).
class CompleteDeliveryUseCase {
  const CompleteDeliveryUseCase(this._repository);

  final DeliveriesRepository _repository;

  Future<Result<void>> call(
    int orderId, {
    required String pickupCode,
    required bool cashCollected,
  }) async {
    final cleanCode = pickupCode.trim();
    if (!DeliveryRules.isValidCode(cleanCode)) {
      return Failed(ValidationFailure(MessageCode.pickupCodeRequired));
    }
    return _repository.completeDelivery(
      orderId,
      pickupCode: cleanCode,
      cashCollected: cashCollected,
    );
  }
}
