import 'dart:convert';

import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';

/// `GET /privacidad/mis-datos` → `{generado_en, cliente, aceptacion_legal,
/// pedidos}`.
abstract final class MyDataModel {
  static MyData fromJson(Object? json) {
    if (json case {
      'cliente': final Map<String, dynamic> cliente,
      'pedidos': final List<dynamic> pedidos,
    }) {
      final legal = json['aceptacion_legal'];
      return MyData(
        identificacion: cliente['identificacion'] as String? ?? '',
        nombres: cliente['nombres'] as String? ?? '',
        apellidos: cliente['apellidos'] as String? ?? '',
        correo: cliente['correo_electronico'] as String? ?? '',
        telefono: cliente['telefono'] as String?,
        tipoCliente: cliente['tipo_cliente'] as String? ?? '',
        registradoEn: _date(cliente['registrado_en']),
        legalVersion: legal is Map ? legal['version'] as String? : null,
        legalAceptadoEn: legal is Map ? _date(legal['aceptado_en']) : null,
        pedidos: pedidos.length,
        exportJson: const JsonEncoder.withIndent('  ').convert(json),
      );
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
}
