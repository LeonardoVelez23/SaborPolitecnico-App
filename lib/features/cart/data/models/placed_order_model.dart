import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';

/// Respuesta de `POST /pedidos` (`data` = el pedido creado).
abstract final class PlacedOrderModel {
  static PlacedOrder fromJson(Object? json) {
    if (json case {'id': final int id, 'valor_total': final num total}) {
      return PlacedOrder(id: id, total: total.toDouble());
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }
}
