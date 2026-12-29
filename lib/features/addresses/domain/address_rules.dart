import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';

/// Campos del formulario de dirección.
enum AddressField { alias, street, reference, location }

/// Reglas puras para direcciones de entrega (M14, fase 1).
abstract final class AddressRules {
  /// Límite del backend por cliente (409 `limite_direcciones`).
  static const int maxAddresses = 5;

  static const int maxAliasLength = 40;
  static const int maxStreetLength = 200;
  static const int maxReferenceLength = 200;

  static MessageCode? validateAlias(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return MessageCode.enterAddressAlias;
    if (trimmed.length > maxAliasLength) return MessageCode.addressAliasTooLong;
    return null;
  }

  static MessageCode? validateStreet(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return MessageCode.enterAddressStreet;
    if (trimmed.length > maxStreetLength) {
      return MessageCode.addressStreetTooLong;
    }
    return null;
  }

  static MessageCode? validateReference(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > maxReferenceLength) {
      return MessageCode.addressReferenceTooLong;
    }
    return null;
  }

  static MessageCode? validatePoint(GeoPoint? point) {
    if (point == null) return MessageCode.addressLocationRequired;
    if (!point.latitude.isFinite || point.latitude.abs() > 90) {
      return MessageCode.invalidLatitude;
    }
    if (!point.longitude.isFinite || point.longitude.abs() > 180) {
      return MessageCode.invalidLongitude;
    }
    return null;
  }

  /// Valida todos los campos del formulario y devuelve los errores por campo.
  static Map<AddressField, MessageCode> validateForm({
    required String alias,
    required String street,
    required GeoPoint? point,
    String? reference,
  }) => {
    AddressField.alias: ?validateAlias(alias),
    AddressField.street: ?validateStreet(street),
    AddressField.reference: ?validateReference(reference),
    AddressField.location: ?validatePoint(point),
  };

  /// Primer error de un [AddressInput], o `null` si es válido.
  static MessageCode? validateInput(AddressInput input) =>
      validateAlias(input.alias) ??
      validateStreet(input.calle) ??
      validateReference(input.referencia) ??
      validatePoint(GeoPoint(input.latitud, input.longitud));

  /// Limpia una referencia opcional; vacía devuelve `null`.
  static String? cleanReference(String? raw) {
    final text = raw?.trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
