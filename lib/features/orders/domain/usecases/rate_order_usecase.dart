import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';

/// Califica con 1 a 5 estrellas un pedido entregado.
class RateOrderUseCase {
  const RateOrderUseCase(this._repository);

  static const minStars = 1;
  static const maxStars = 5;

  final OrdersRepository _repository;

  /// [stars] debe estar entre [minStars] y [maxStars] (la vista no ofrece
  /// otro valor).
  Future<Result<int>> call(int orderId, int stars) {
    assert(
      stars >= minStars && stars <= maxStars,
      'Las estrellas van de $minStars a $maxStars',
    );
    return _repository.rateOrder(orderId, stars);
  }
}
