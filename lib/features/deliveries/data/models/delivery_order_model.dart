import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';

const _invalid = ServerException.of(MessageCode.unexpectedResponse);

/// Mapea la respuesta de `GET /entregas`: `{disponibles: [...], mias: [...]}`.
///
/// Privacidad (RN-93): solo lee dirección y teléfono del cliente para los
/// pedidos de `mias`; en `disponibles` siempre quedan en `null`.
abstract final class DeliveryOrderModel {
  static DeliveriesBoard boardFromJson(Object? json) {
    if (json is! Map) throw _invalid;
    final rawMine = json['mias'];
    final rawAvailable = json['disponibles'];
    if (rawMine != null && rawMine is! List) throw _invalid;
    if (rawAvailable != null && rawAvailable is! List) throw _invalid;
    return DeliveriesBoard(
      mias: [
        if (rawMine is List)
          for (final item in rawMine.whereType<Map<String, dynamic>>())
            fromJson(item, isMine: true),
      ],
      disponibles: [
        if (rawAvailable is List)
          for (final item in rawAvailable.whereType<Map<String, dynamic>>())
            fromJson(item, isMine: false),
      ],
    );
  }

  static DeliveryOrder fromJson(
    Map<String, dynamic> json, {
    required bool isMine,
  }) {
    final id = _int(json['id']);
    if (id == null) throw _invalid;
    final rawEstado = _text(json['estado']);
    final estado = rawEstado == null
        ? DeliveryStatus.listo
        : DeliveryStatus.fromApi(rawEstado);
    final rawLines = json['detalles'] ?? json['productos'];
    return DeliveryOrder(
      id: id,
      estado: estado,
      estadoRaw: estado == DeliveryStatus.desconocido ? rawEstado : null,
      total:
          _nonNegativeDouble(json['valor_total']) ??
          _nonNegativeDouble(json['total']) ??
          0,
      costoEnvio: _nonNegativeDouble(json['costo_envio']) ?? 0,
      distanciaKm: _nonNegativeDouble(json['distancia_km']),
      pagado: _isPaid(json),
      lines: [
        if (rawLines is List)
          for (final d in rawLines.whereType<Map<String, dynamic>>()) _line(d),
      ],
      isMine: isMine,
      readySince: _readySince(json),
      enCaminoEn: _instant(json['en_camino_en']),
      codigoBloqueado: json['codigo_bloqueado'] == true,
      cliente: isMine ? _customer(json) : null,
      direccion: isMine
          ? _destination(json['direccion_entrega'] ?? json['direccion'])
          : null,
    );
  }

  static bool _isPaid(Map<String, dynamic> json) {
    if (json['pagado'] is bool) return json['pagado'] as bool;
    final pago = json['pago'];
    if (pago is Map) return pago['estado'] == 'aprobado';
    return false;
  }

  static DateTime? _readySince(Map<String, dynamic> json) {
    for (final key in [
      'listo_en',
      'updatedAt',
      'updated_at',
      'actualizado_en',
    ]) {
      final parsed = _instant(json[key]);
      if (parsed != null) return parsed;
    }
    final fecha = _text(json['fecha']);
    final hora = _text(json['hora']);
    if (fecha != null && hora != null) {
      final parsed = DateTime.tryParse('${fecha}T$hora');
      if (parsed != null) return parsed;
    }
    for (final key in ['createdAt', 'created_at', 'creado_en']) {
      final parsed = _instant(json[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  static DeliveryLine _line(Map<String, dynamic> json) {
    final producto = json['producto'];
    final nombre = switch (producto) {
      {'nombre': final String name} => name,
      _ => _text(json['nombre']) ?? '',
    };
    return DeliveryLine(
      nombre: nombre,
      cantidad: _int(json['cantidad']) ?? 0,
      nota: _text(json['nota']),
    );
  }

  static DeliveryCustomer? _customer(Map<String, dynamic> json) {
    final raw = json['cliente'];
    if (raw is Map) {
      final full = '${raw['nombres'] ?? ''} ${raw['apellidos'] ?? ''}'.trim();
      final name = full.isNotEmpty ? full : (_text(raw['nombre']) ?? '');
      final phone = _text(raw['telefono']);
      if (name.isEmpty && phone == null) return null;
      return DeliveryCustomer(nombre: name, telefono: phone);
    }
    final name = _text(json['cliente_nombre']) ?? '';
    final phone = _text(json['cliente_telefono']);
    if (name.isEmpty && phone == null) return null;
    return DeliveryCustomer(nombre: name, telefono: phone);
  }

  static DeliveryDestination? _destination(Object? json) {
    if (json is! Map) return null;
    final alias = _text(json['alias']) ?? '';
    final calle = _text(json['calle']) ?? '';
    final referencia = _text(json['referencia']);
    final lat = _coordinate(json['latitud'], 90);
    final lng = _coordinate(json['longitud'], 180);
    if (alias.isEmpty && calle.isEmpty && lat == null && lng == null) {
      return null;
    }
    return DeliveryDestination(
      alias: alias,
      calle: calle,
      referencia: referencia,
      latitud: lat,
      longitud: lng,
    );
  }

  static int? _int(Object? value) => switch (value) {
    final int n => n,
    final String s => int.tryParse(s.trim()),
    _ => null,
  };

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

  static double? _coordinate(Object? value, double limit) {
    final number = _double(value);
    if (number == null || number.abs() > limit) return null;
    return number;
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
}
