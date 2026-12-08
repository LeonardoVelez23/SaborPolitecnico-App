import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';

abstract interface class OrdersRepository {
  /// Pedidos del cliente de la sesión, del más reciente al más antiguo.
  Future<Result<List<Order>>> getMyOrders();

  /// Inicia el pago con tarjeta en Payphone y devuelve la página de pago,
  /// que se abre en el navegador. El backend confirma el resultado.
  Future<Result<Uri>> startCardPayment(int orderId);

  /// Pagos del cliente ("Mis pagos"), del más reciente al más antiguo.
  Future<Result<List<PaymentRecord>>> getMyPayments();

  /// Califica con 1 a 5 estrellas un pedido entregado; devuelve las
  /// estrellas guardadas. El servidor rechaza una segunda calificación.
  Future<Result<int>> rateOrder(int orderId, int stars);
}
