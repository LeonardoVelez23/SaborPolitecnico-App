import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';

/// `{id, nombre, estado: 'activo'|'suspendido', motivo_suspension,
/// suspendido_en}`.
abstract final class RestaurantStatusModel {
  static RestaurantStatus fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final id = json['id'];
    final estado = json['estado'];
    if (id is! int || estado is! String) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final motivo = json['motivo_suspension'];
    final since = json['suspendido_en'];
    return RestaurantStatus(
      id: id,
      nombre: '${json['nombre'] ?? ''}',
      suspendido: estado == 'suspendido',
      motivo: motivo is String && motivo.trim().isNotEmpty
          ? motivo.trim()
          : null,
      suspendidoEn: since is String
          ? DateTime.tryParse(since)?.toLocal()
          : null,
      membershipNotice: switch (json['membresia_estado']) {
        'por_vencer' => MembershipNotice.expiring,
        'vencida' => MembershipNotice.expired,
        _ => MembershipNotice.none,
      },
      membershipEndsOn: _day(json['membresia_vence_en']),
    );
  }

  /// `YYYY-MM-DD` a solo fecha.
  static DateTime? _day(Object? value) {
    if (value is! String || value.length < 10) return null;
    final parsed = DateTime.tryParse(value.substring(0, 10));
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }
}
