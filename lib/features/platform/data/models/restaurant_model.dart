import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';

/// `Restaurante` de la API con los campos de membresía.
abstract final class RestaurantModel {
  static Restaurant fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final id = json['id'];
    if (id is! int) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final since = json['suspendido_en'];
    return Restaurant(
      id: id,
      nombre: '${json['nombre'] ?? ''}',
      suspendido: json['estado'] == 'suspendido',
      motivo: _text(json['motivo_suspension']),
      suspendidoEn: since is String
          ? DateTime.tryParse(since)?.toLocal()
          : null,
      suspensionOrigin: SuspensionOrigin.fromApi(json['suspension_origen']),
      membership: MembershipStatus.fromApi(json['membresia_estado']),
      venceEn: parseDate(json['membresia_vence_en']),
      diasRestantes: switch (json['membresia_dias_restantes']) {
        final num n => n.toInt(),
        _ => null,
      },
      sucursalesTotal: switch (json['sucursales_total']) {
        final num n => n.toInt(),
        _ => 0,
      },
      ruc: _text(json['ruc']),
      telefono: _text(json['telefono']),
      correo: _text(json['correo_electronico']),
    );
  }

  static List<Restaurant> listFromJson(Object? json) {
    if (json is! List) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    return [for (final item in json) fromJson(item)];
  }

  /// `YYYY-MM-DD` (o ISO con hora) a solo fecha; `null` si no es una fecha.
  static DateTime? parseDate(Object? value) {
    if (value is! String || value.length < 10) return null;
    final parsed = DateTime.tryParse(value.substring(0, 10));
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
}

/// `Sucursal` de `GET /sucursales/gestion`.
abstract final class PlatformBranchModel {
  static PlatformBranch fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final id = json['id'];
    final restaurantId = json['restaurante_id'];
    if (id is! int || restaurantId is! int) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    return PlatformBranch(
      id: id,
      restauranteId: restaurantId,
      nombre: '${json['nombre'] ?? ''}',
      direccion: '${json['direccion'] ?? ''}',
      activa: json['activa'] != false,
    );
  }

  static List<PlatformBranch> listFromJson(Object? json) {
    if (json is! List) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final branches = <PlatformBranch>[];
    for (final item in json) {
      if (item is! Map<String, dynamic>) continue;
      final id = item['id'];
      final restaurantId = item['restaurante_id'];
      if (id is! int || restaurantId is! int) continue;
      branches.add(
        PlatformBranch(
          id: id,
          restauranteId: restaurantId,
          nombre: '${item['nombre'] ?? ''}',
          direccion: '${item['direccion'] ?? ''}',
          activa: item['activa'] != false,
        ),
      );
    }
    return branches;
  }
}
