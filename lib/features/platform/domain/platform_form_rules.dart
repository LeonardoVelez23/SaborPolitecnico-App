import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';

/// Reglas de los formularios del superadmin (restaurante, sucursal y
/// administrador). Mismas validaciones del servidor (`restauranteService`,
/// `empleadoService`); Dart puro. Devuelven `null` si es válido.
abstract final class PlatformFormRules {
  static const maxName = 150;
  static const maxAddress = 255;
  static const maxPhone = 20;
  static const maxEmail = 150;
  static const maxIdentification = 20;
  static const maxPersonName = 100;
  static const rucLength = 13;

  static final _ruc = RegExp(r'^\d{13}$');
  static final _number = RegExp(r'^[+-]?\d+(\.\d+)?$');

  static MessageCode? _limited(String value, int max) =>
      value.trim().length > max ? MessageCode.fieldTooLong : null;

  static MessageCode? restaurantName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterRestaurantName;
    return _limited(v, maxName);
  }

  static MessageCode? branchName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterBranchName;
    return _limited(v, maxName);
  }

  static MessageCode? address(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterAddress;
    return _limited(v, maxAddress);
  }

  /// RUC opcional: vacío o 13 dígitos.
  static MessageCode? ruc(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    return _ruc.hasMatch(v) ? null : MessageCode.invalidRuc;
  }

  /// Teléfono opcional: el servidor solo limita el largo.
  static MessageCode? phone(String? value) => _limited(value ?? '', maxPhone);

  /// Correo opcional (restaurante): vacío o con forma de correo.
  static MessageCode? optionalEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (v.length > maxEmail) return MessageCode.fieldTooLong;
    return Validators.email(v);
  }

  /// Correo obligatorio (administrador).
  static MessageCode? requiredEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterAdminEmail;
    if (v.length > maxEmail) return MessageCode.fieldTooLong;
    return Validators.email(v);
  }

  static MessageCode? identification(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterAdminIdentification;
    return _limited(v, maxIdentification);
  }

  static MessageCode? firstNames(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterAdminNames;
    return _limited(v, maxPersonName);
  }

  static MessageCode? surnames(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterAdminSurnames;
    return _limited(v, maxPersonName);
  }

  /// Número con punto o coma decimal; `null` si no es un número.
  static double? parseCoordinate(String? value) {
    final v = (value ?? '').trim().replaceAll(',', '.');
    if (!_number.hasMatch(v)) return null;
    return double.tryParse(v);
  }

  /// Latitud opcional (vacía es válida); las dos van juntas ([pair]).
  static MessageCode? latitude(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final n = parseCoordinate(value);
    return n == null || n < -90 || n > 90 ? MessageCode.invalidLatitude : null;
  }

  static MessageCode? longitude(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final n = parseCoordinate(value);
    return n == null || n < -180 || n > 180
        ? MessageCode.invalidLongitude
        : null;
  }

  /// Si solo uno de los dos tiene valor, el otro pide completarse.
  static MessageCode? pair(String? latitude, String? longitude) {
    final hasLat = (latitude ?? '').trim().isNotEmpty;
    final hasLng = (longitude ?? '').trim().isNotEmpty;
    return hasLat == hasLng ? null : MessageCode.coordinatesTogether;
  }
}
