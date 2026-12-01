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
  // Mismas expresiones que el backend (`src/utils/password.js`, RNF-05):
  // una letra acentuada o la ñ cuentan como carácter especial, no como
  // mayúscula.
  static final _mayuscula = RegExp('[A-Z]');
  static final _numero = RegExp('[0-9]');
  static final _especial = RegExp('[^A-Za-z0-9]');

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
    return passwordChecks(v).allMet ? null : MessageCode.passwordPolicy;
  }

  /// Cada requisito de la política por separado, para la lista en vivo del
  /// formulario (`PasswordRequirements`). Es la misma regla que [password].
  static PasswordChecks passwordChecks(String value) => PasswordChecks(
    minLength: value.length >= 8,
    uppercase: _mayuscula.hasMatch(value),
    number: _numero.hasMatch(value),
    special: _especial.hasMatch(value),
  );

  static MessageCode? confirmPassword(String? value, String password) =>
      value == password ? null : MessageCode.passwordsDontMatch;

  static MessageCode? otp(String? value) =>
      _otp.hasMatch(value?.trim() ?? '') ? null : MessageCode.otpSixDigits;
}

/// Requisitos de la contraseña (RNF-05) y si se cumplen.
class PasswordChecks {
  const PasswordChecks({
    required this.minLength,
    required this.uppercase,
    required this.number,
    required this.special,
  });

  /// Al menos 8 caracteres.
  final bool minLength;

  /// Al menos una mayúscula (A–Z).
  final bool uppercase;

  /// Al menos un número.
  final bool number;

  /// Al menos un carácter especial (lo que no es letra A–Z sin tilde ni
  /// número; incluye la ñ, las tildes y el espacio, como el backend).
  final bool special;

  bool get allMet => minLength && uppercase && number && special;
}
