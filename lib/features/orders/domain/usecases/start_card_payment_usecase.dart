import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';

/// Pago con tarjeta por Payphone (RF-22): devuelve la página de pago.
class StartCardPaymentUseCase {
  const StartCardPaymentUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<Uri>> call(int orderId) =>
      _repository.startCardPayment(orderId);
}
