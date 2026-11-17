import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_place_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';

/// Pago de `GET /pagos/mios`: `{id, fecha (ISO), valor, metodo_pago,
/// numero_referencia, estado, pedido: {id, sucursal: {...}, ...}}`.
abstract final class PaymentRecordModel {
  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);

  static List<PaymentRecord> listFromJson(Object? json) {
    if (json is! List) throw _invalid;
    return [for (final item in json) fromJson(item)];
  }

  static PaymentRecord fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'fecha': final String fecha,
      'valor': final num valor,
      'pedido': {'id': final int orderId} && final Map<String, Object?> pedido,
    }) {
      final date = DateTime.tryParse(fecha);
      final metodo = PaymentMethod.tryParse(json['metodo_pago']);
      final estado = PaymentStatus.tryParse(json['estado']);
      if (date == null || metodo == null || estado == null) throw _invalid;
      final referencia = json['numero_referencia'];
      return PaymentRecord(
        id: id,
        orderId: orderId,
        fecha: date.toLocal(),
        valor: valor.toDouble(),
        metodo: metodo,
        estado: estado,
        referencia: referencia is String && referencia.isNotEmpty
            ? referencia
            : null,
        place: OrderPlaceModel.fromJson(pedido['sucursal']),
      );
    }
    throw _invalid;
  }
}
