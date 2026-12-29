import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';

/// Cotiza el envío a domicilio con `POST entregas/cotizar`.
class QuoteDeliveryUseCase {
  const QuoteDeliveryUseCase(this._repository);

  final CartRepository _repository;

  Future<Result<DeliveryQuote>> call({
    required int sucursalId,
    required int direccionId,
    required double subtotal,
  }) => _repository.quoteDelivery(
    sucursalId: sucursalId,
    direccionId: direccionId,
    subtotal: subtotal,
  );
}
