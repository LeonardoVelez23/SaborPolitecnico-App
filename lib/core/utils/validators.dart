import 'package:sabor_politecnico/core/errors/message_code.dart';

/// Validaciones de formularios. Dart puro: las usan los use cases (antes de
/// llamar a la API) y las vistas (mensajes junto a cada campo).
///
/// Devuelven `null` si el valor es válido o el código del error; la vista lo
/// traduce con `context.l10n.message(code)`.
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _telefono = RegExp(r'^\+?\d{7,15}$');
  static final _otp = RegExp(r'^\d{6}$');
  static final _mayuscula = RegExp('[A-ZÁÉÍÓÚÑ]');
  static final _numero = RegExp(r'\d');
  static final _especial = RegExp(r'[^A-Za-z0-9ÁÉÍÓÚÑáéíóúñ\s]');

  /// [ifEmpty] es el mensaje para el campo vacío (p. ej. `enterNames`).
  static MessageCode? required(String? value, MessageCode ifEmpty) =>
      (value == null || value.trim().isEmpty) ? ifEmpty : null;

  static MessageCode? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return MessageCode.enterEmail;
    return _email.hasMatch(v) ? null : MessageCode.invalidEmail;
  }

  /// Teléfono opcional: vacío es válido.
  static MessageCode? optionalPhone(String? value) {
    final v = value?.replaceAll(RegExp(r'[\s-]'), '') ?? '';
    if (v.isEmpty) return null;
    return _telefono.hasMatch(v) ? null : MessageCode.invalidPhone;
  }

  /// Misma política que el backend (RNF-05).
  static MessageCode? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return MessageCode.enterPassword;
    final valid =
        v.length >= 8 &&
        _mayuscula.hasMatch(v) &&
        _numero.hasMatch(v) &&
        _especial.hasMatch(v);
    return valid ? null : MessageCode.passwordPolicy;
  }

  static MessageCode? confirmPassword(String? value, String password) =>
      value == password ? null : MessageCode.passwordsDontMatch;

  static MessageCode? otp(String? value) =>
      _otp.hasMatch(value?.trim() ?? '') ? null : MessageCode.otpSixDigits;
}
