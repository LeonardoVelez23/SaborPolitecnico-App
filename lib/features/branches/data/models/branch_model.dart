import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_delivery.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_schedule.dart';

/// Sucursal de `GET /sucursales`: `{id, nombre, direccion, telefono,
/// horario, abierta, latitud, longitud, restaurante: {id, nombre}}`.
/// `latitud`, `longitud` y `horario` pueden faltar o ser `null`; también
/// `etiquetas_cocina`, `calificacion_promedio`, `calificaciones_total`,
/// `pausada_hasta` y `motivo_pausa` (RF-100).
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
        cuisineTags: _tags(json['etiquetas_cocina']),
        ratingAverage: _rating(json['calificacion_promedio']),
        ratingCount: _count(json['calificaciones_total']),
        estimatedMinutes: _minutes(json['tiempo_estimado_min']),
        pausadaHasta: _instant(json['pausada_hasta']),
        motivoPausa: _text(json['motivo_pausa']),
        envio: _delivery(json['envio']),
      );
    }
    throw _invalid;
  }

  /// Lista de textos; cualquier otra cosa es "sin etiquetas".
  static List<String> _tags(Object? value) => value is List
      ? [
          for (final tag in value)
            if (tag is String && tag.trim().isNotEmpty) tag.trim(),
        ]
      : const [];

  /// Nota entre 0 y 5 (número o texto numérico); si no, `null`.
  static double? _rating(Object? value) {
    final number = switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };
    if (number == null || !number.isFinite || number < 0 || number > 5) {
      return null;
    }
    return number;
  }

  static int _count(Object? value) {
    final number = switch (value) {
      final num n => n.toInt(),
      final String s => int.tryParse(s),
      _ => null,
    };
    return number == null || number < 0 ? 0 : number;
  }

  /// Minutos enteros positivos (número o texto); si no, `null`.
  static int? _minutes(Object? value) {
    final number = switch (value) {
      final num n when n.isFinite => n.round(),
      final String s => int.tryParse(s.trim()),
      _ => null,
    };
    return number == null || number <= 0 ? null : number;
  }

  /// Instante ISO 8601 en hora local; `null` si falta o no se lee.
  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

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

  /// Configuración de envío `{radio_km, costo, minimo, minutos_extra}` o `null`.
  static BranchDelivery? _delivery(Object? value) {
    if (value is! Map) return null;
    final radioKm = _nonNegativeDouble(value['radio_km']);
    final costo = _nonNegativeDouble(value['costo']);
    final minimo = _nonNegativeDouble(value['minimo']);
    final minutosExtra = _nonNegativeInt(value['minutos_extra']);
    if (radioKm == null ||
        radioKm <= 0 ||
        costo == null ||
        minimo == null ||
        minutosExtra == null) {
      return null;
    }
    return BranchDelivery(
      radioKm: radioKm,
      costo: costo,
      minimo: minimo,
      minutosExtra: minutosExtra,
    );
  }

  static double? _nonNegativeDouble(Object? value) {
    final number = switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s.trim()),
      _ => null,
    };
    if (number == null || !number.isFinite || number < 0) return null;
    return number;
  }

  static int? _nonNegativeInt(Object? value) {
    final number = switch (value) {
      final num n when n.isFinite => n.round(),
      final String s => int.tryParse(s.trim()),
      _ => null,
    };
    return number == null || number < 0 ? null : number;
  }
}
