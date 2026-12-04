import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_schedule.dart';

/// Sucursal de `GET /sucursales`: `{id, nombre, direccion, telefono,
/// horario, abierta, latitud, longitud, restaurante: {id, nombre}}`.
/// `latitud`, `longitud` y `horario` pueden faltar o ser `null`.
abstract final class BranchModel {
  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);

  static List<Branch> listFromJson(Object? json) {
    if (json is! List) throw _invalid;
    return [for (final item in json) fromJson(item)];
  }

  static Branch fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'nombre': final String nombre,
      'direccion': final String direccion,
      'abierta': final bool abierta,
      'restaurante': {
        'id': final int restauranteId,
        'nombre': final String restauranteNombre,
      },
    }) {
      final telefono = json['telefono'];
      return Branch(
        id: id,
        nombre: nombre,
        direccion: direccion,
        restauranteId: restauranteId,
        restauranteNombre: restauranteNombre,
        abierta: abierta,
        telefono: telefono is String && telefono.isNotEmpty ? telefono : null,
        latitud: _coordinate(json['latitud'], 90),
        longitud: _coordinate(json['longitud'], 180),
        horario: BranchSchedule.fromJson(json['horario']),
        googlePlaceId: _text(json['google_place_id']),
      );
    }
    throw _invalid;
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  /// Número (o texto numérico, como envía Postgres los decimales) dentro de
  /// ±[limit]; cualquier otra cosa se toma como "sin coordenada".
  static double? _coordinate(Object? value, double limit) {
    final number = switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };
    if (number == null || !number.isFinite || number.abs() > limit) {
      return null;
    }
    return number;
  }
}
