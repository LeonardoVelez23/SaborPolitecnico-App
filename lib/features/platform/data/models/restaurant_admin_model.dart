import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';

/// `Empleado` de la API visto como administrador de restaurante.
abstract final class RestaurantAdminModel {
  static RestaurantAdmin fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final id = json['id'];
    if (id is! int) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    final phone = json['telefono'];
    return RestaurantAdmin(
      id: id,
      restauranteId: switch (json['restaurante_id']) {
        final int r => r,
        _ => 0,
      },
      nombres: '${json['nombres'] ?? ''}',
      apellidos: '${json['apellidos'] ?? ''}',
      correo: '${json['correo_electronico'] ?? ''}',
      telefono: phone is String && phone.trim().isNotEmpty
          ? phone.trim()
          : null,
    );
  }

  /// Solo los `admin_restaurante` de [restaurantId].
  static List<RestaurantAdmin> listFromJson(
    Object? json, {
    required int restaurantId,
  }) {
    if (json is! List) {
      throw const ServerException.of(MessageCode.unexpectedResponse);
    }
    return [
      for (final item in json)
        if (item is Map<String, dynamic> &&
            item['restaurante_id'] == restaurantId &&
            '${item['cargo']}'.trim().toLowerCase() ==
                RestaurantAdminInput.cargo)
          fromJson(item),
    ];
  }
}
