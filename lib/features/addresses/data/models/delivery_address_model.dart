import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';

/// Dirección de `GET/POST/PUT /direcciones`: `{id, alias, calle, referencia?,
/// latitud, longitud}`.
abstract final class DeliveryAddressModel {
  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);

  static List<DeliveryAddress> listFromJson(Object? json) {
    if (json is! List) throw _invalid;
    return [for (final item in json) fromJson(item)];
  }

  static DeliveryAddress fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'alias': final String alias,
      'calle': final String calle,
    }) {
      final lat = _coordinate(json['latitud'], 90);
      final lng = _coordinate(json['longitud'], 180);
      if (lat == null || lng == null) throw _invalid;
      return DeliveryAddress(
        id: id,
        alias: alias,
        calle: calle,
        referencia: _text(json['referencia']),
        latitud: lat,
        longitud: lng,
      );
    }
    throw _invalid;
  }

  static Map<String, Object?> toJson(AddressInput input) => {
    'alias': input.alias,
    'calle': input.calle,
    'referencia': input.referencia,
    'latitud': input.latitud,
    'longitud': input.longitud,
  };

  static String? _text(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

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
