import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/image_url.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_place_model.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

/// Pedido de `GET /pedidos/mios`: `{id, fecha: 'AAAA-MM-DD', hora:
/// 'HH:mm:ss', modalidad, estado, valor_total, detalles: [...], pago:
/// {fecha, valor, metodo_pago, numero_referencia, estado}, sucursal: {nombre,
/// restaurante: {nombre}}, calificacion: 1..5 | null, hora_retiro?,
/// listo_estimado_en?, codigo_retiro?, costo_envio?, direccion_entrega?,
/// en_camino_en?, llegada_estimada_en?}`.
///
/// Un estado o modalidad desconocidos nunca rompen la app.
abstract final class OrderModel {
  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);

  static List<Order> listFromJson(Object? json) {
    if (json is! List) throw _invalid;
    return [for (final item in json) fromJson(item)];
  }

  static Order fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'fecha': final String fecha,
      'hora': final String hora,
      'detalles': final List<dynamic> detalles,
    }) {
      final total = _double(json['valor_total']);
      final createdAt = DateTime.tryParse('${fecha}T$hora');
      if (total == null || createdAt == null) {
        throw _invalid;
      }
      final rawEstado = json['estado'];
      final rawModalidad = json['modalidad'];
      final estado = OrderStatus.fromApi(rawEstado);
      final modalidad = OrderModality.fromApi(rawModalidad);
      return Order(
        id: id,
        createdAt: createdAt,
        modalidad: modalidad,
        estado: estado,
        total: total,
        lines: [for (final d in detalles) _line(d)],
        payment: _payment(json['pago']),
        place: OrderPlaceModel.fromJson(json['sucursal']),
        calificacion: _rating(json['calificacion']),
        horaRetiro: _instant(json['hora_retiro']),
        listoEstimadoEn: _instant(json['listo_estimado_en']),
        codigoRetiro: _pickupCode(json['codigo_retiro']),
        costoEnvio: _nonNegativeDouble(json['costo_envio']) ?? 0,
        direccionEntrega: _deliveryAddress(json['direccion_entrega']),
        enCaminoEn: _instant(json['en_camino_en']),
        llegadaEstimadaEn: _instant(json['llegada_estimada_en']),
        estadoRaw: estado == OrderStatus.desconocido ? _text(rawEstado) : null,
        modalidadRaw: modalidad == OrderModality.desconocida
            ? _text(rawModalidad)
            : null,
      );
    }
    throw _invalid;
  }

  static OrderDeliveryAddress? _deliveryAddress(Object? json) {
    if (json is! Map) return null;
    final alias = _text(json['alias']);
    final calle = _text(json['calle']);
    if (alias == null && calle == null) return null;
    return OrderDeliveryAddress(
      alias: alias ?? '',
      calle: calle ?? '',
      referencia: _text(json['referencia']),
      latitud: _double(json['latitud']),
      longitud: _double(json['longitud']),
    );
  }

  static double? _double(Object? value) {
    final number = switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s.trim()),
      _ => null,
    };
    return number != null && number.isFinite ? number : null;
  }

  static double? _nonNegativeDouble(Object? value) {
    final number = _double(value);
    return number == null || number < 0 ? null : number;
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  /// Instante ISO 8601 (con zona) en hora local; `null` si falta o no se lee.
  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  /// Código de retiro de 4 dígitos; cualquier otra cosa es «sin código».
  static String? _pickupCode(Object? value) =>
      value is String && RegExp(r'^\d{4}$').hasMatch(value) ? value : null;

  /// Estrellas 1 a 5; cualquier otra cosa es "sin calificar".
  static int? _rating(Object? value) =>
      value is int && value >= 1 && value <= 5 ? value : null;

  static OrderLine _line(Object? json) {
    if (json case {
      'cantidad': final int cantidad,
      'precio_unitario': final num precio,
      'subtotal': final num subtotal,
    }) {
      final producto = json['producto'];
      return OrderLine(
        // El producto pudo eliminarse del catálogo.
        nombre: producto is Map ? producto['nombre'] as String? ?? '' : '',
        imagenCodigo: producto is Map && producto['imagen_codigo'] is String
            ? producto['imagen_codigo'] as String
            : null,
        imageUrl: producto is Map
            ? parseImageUrl(producto['imagen_url'])
            : null,
        productoId: switch ((json['producto_id'], producto)) {
          (final int id, _) => id,
          (_, {'id': final int id}) => id,
          _ => null,
        },
        nota: switch (json['nota']) {
          final String nota when nota.trim().isNotEmpty => nota.trim(),
          _ => null,
        },
        cantidad: cantidad,
        precioUnitario: precio.toDouble(),
        subtotal: subtotal.toDouble(),
      );
    }
    throw _invalid;
  }

  static Payment? _payment(Object? json) {
    if (json case {'valor': final num valor}) {
      final metodo = PaymentMethod.tryParse(json['metodo_pago']);
      final estado = PaymentStatus.tryParse(json['estado']);
      if (metodo == null || estado == null) throw _invalid;
      final referencia = json['numero_referencia'];
      final fecha = json['fecha'];
      return Payment(
        valor: valor.toDouble(),
        metodo: metodo,
        estado: estado,
        referencia: referencia is String && referencia.isNotEmpty
            ? referencia
            : null,
        fecha: fecha is String ? DateTime.tryParse(fecha)?.toLocal() : null,
      );
    }
    return null;
  }
}
