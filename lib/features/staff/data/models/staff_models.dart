import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';

const _invalid = ServerException.of(MessageCode.unexpectedResponse);

List<Map<String, dynamic>> _list(Object? json) {
  if (json is List) return json.whereType<Map<String, dynamic>>().toList();
  throw _invalid;
}

/// Los decimales pueden llegar como número o como texto.
double _decimal(Object? value) => switch (value) {
  final num n => n.toDouble(),
  final String s => double.tryParse(s) ?? 0,
  _ => 0,
};

double? _nonNegativeDouble(Object? value) {
  final number = switch (value) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s.trim()),
    _ => null,
  };
  if (number == null || !number.isFinite || number < 0) return null;
  return number;
}

int? _int(Object? value) => switch (value) {
  final int n => n,
  final String s => int.tryParse(s),
  _ => null,
};

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

DateTime? _instant(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Pedido de `GET /pedidos` para el personal: `{id, fecha, hora, modalidad,
/// estado, valor_total, empleado_id, empleado_preparacion_id, repartidor_id?,
/// repartidor?: {nombres, apellidos}, costo_envio?, distancia_km?,
/// en_camino_en?, cliente: {nombres, apellidos, es_consumidor_final},
/// mesa: {id, nombre}, detalles: [{cantidad, nota?, producto: {nombre}}],
/// hora_retiro?, aviso_demora_en?}`.
///
/// Un estado o modalidad desconocidos nunca rompen la lista.
abstract final class StaffOrderModel {
  static List<StaffOrder> listFromJson(Object? json) =>
      _list(json).map(fromJson).toList();

  static StaffOrder fromJson(Map<String, dynamic> json) {
    final id = _int(json['id']);
    final rawEstado = _text(json['estado']);
    final rawModalidad = _text(json['modalidad']);
    final createdAt = DateTime.tryParse('${json['fecha']}T${json['hora']}');
    if (id == null || rawEstado == null || createdAt == null) throw _invalid;
    final estado = StaffOrderStatus.fromApi(rawEstado);
    final modalidad = StaffOrderModality.fromApi(rawModalidad);
    final detalles = json['detalles'];
    return StaffOrder(
      id: id,
      createdAt: createdAt,
      estado: estado,
      enLinea: modalidad == StaffOrderModality.enLinea,
      modalidad: modalidad,
      total: _decimal(json['valor_total']),
      lines: [
        if (detalles is List)
          for (final d in detalles.whereType<Map<String, dynamic>>())
            StaffOrderLine(
              nombre: switch (d['producto']) {
                {'nombre': final String nombre} => nombre,
                _ => '',
              },
              cantidad: _int(d['cantidad']) ?? 0,
              nota: switch (d['nota']) {
                final String nota when nota.trim().isNotEmpty => nota.trim(),
                _ => null,
              },
            ),
      ],
      mesa: switch (json['mesa']) {
        {'id': final Object mesaId, 'nombre': final String nombre}
            when _int(mesaId) != null =>
          TableRef(id: _int(mesaId)!, nombre: nombre),
        _ => null,
      },
      clienteNombre: _clientName(json['cliente']),
      empleadoId: _int(json['empleado_id']),
      preparacionId: _int(json['empleado_preparacion_id']),
      repartidorId: _int(json['repartidor_id']),
      repartidorNombre: _driverName(json),
      costoEnvio: _nonNegativeDouble(json['costo_envio']) ?? 0,
      distanciaKm: _nonNegativeDouble(json['distancia_km']),
      enCaminoEn: _instant(json['en_camino_en']),
      estadoRaw: estado == StaffOrderStatus.desconocido ? rawEstado : null,
      modalidadRaw: modalidad == StaffOrderModality.desconocida
          ? rawModalidad
          : null,
      requiereCodigo: json['requiere_codigo'] is bool
          ? json['requiere_codigo'] as bool
          : null,
      codigoBloqueado: json['codigo_bloqueado'] == true,
      avisoDemoraEn: _instant(json['aviso_demora_en']),
      horaRetiro: _instant(json['hora_retiro']),
    );
  }

  /// El consumidor final (RN-38) no tiene nombre que mostrar.
  static String? _clientName(Object? json) {
    if (json is! Map) return null;
    if (json['es_consumidor_final'] == true ||
        json['identificacion'] == '9999999999999') {
      return null;
    }
    final name = '${json['nombres'] ?? ''} ${json['apellidos'] ?? ''}'.trim();
    return name.isEmpty ? null : name;
  }

  /// Nombre del repartidor asignado (`repartidor: {nombres, apellidos}` o
  /// `repartidor_nombre`); nunca incluye datos de contacto.
  static String? _driverName(Map<String, dynamic> json) {
    final rep = json['repartidor'];
    if (rep is Map) {
      final full = '${rep['nombres'] ?? ''} ${rep['apellidos'] ?? ''}'.trim();
      if (full.isNotEmpty) return full;
      final nombre = _text(rep['nombre']);
      if (nombre != null) return nombre;
    }
    return _text(json['repartidor_nombre']);
  }
}

/// Pago de `GET /pagos`: `{id, pedido_id, estado, metodo_pago}`.
abstract final class StaffPaymentModel {
  static List<StaffPayment> listFromJson(Object? json) => [
    for (final p in _list(json)) ?_parse(p),
  ];

  static StaffPayment? _parse(Map<String, dynamic> json) {
    final id = _int(json['id']);
    final orderId = _int(json['pedido_id']);
    final estado = StaffPaymentStatus.tryParse(json['estado']);
    final metodo = StaffPaymentMethod.tryParse(json['metodo_pago']);
    if (id == null || orderId == null || estado == null || metodo == null) {
      return null;
    }
    return StaffPayment(
      id: id,
      orderId: orderId,
      estado: estado,
      metodo: metodo,
    );
  }
}

/// Mesa de `GET /mesas`: `{id, nombre, activa, ocupada, pedidos_abiertos,
/// total_pendiente}`.
abstract final class DiningTableModel {
  static List<DiningTable> listFromJson(Object? json) => [
    for (final t in _list(json))
      if (t['activa'] != false) fromJson(t),
  ];

  static DiningTable fromJson(Map<String, dynamic> json) {
    final id = _int(json['id']);
    final nombre = json['nombre'];
    if (id == null || nombre is! String) throw _invalid;
    final abiertos = _int(json['pedidos_abiertos']) ?? 0;
    return DiningTable(
      id: id,
      nombre: nombre,
      ocupada: json['ocupada'] == true || abiertos > 0,
      pedidosAbiertos: abiertos,
      totalPendiente: _decimal(json['total_pendiente']),
    );
  }
}
