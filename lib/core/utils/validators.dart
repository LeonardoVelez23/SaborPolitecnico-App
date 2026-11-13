/// Validaciones de formularios. Dart puro: las usan los use cases (antes de
/// llamar a la API) y las vistas (mensajes junto a cada campo).
///
/// Devuelven `null` si el valor es válido o el mensaje de error.
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _telefono = RegExp(r'^\+?\d{7,15}$');
  static final _otp = RegExp(r'^\d{6}$');
  static final _mayuscula = RegExp('[A-ZÁÉÍÓÚÑ]');
  static final _numero = RegExp(r'\d');
  static final _especial = RegExp(r'[^A-Za-z0-9ÁÉÍÓÚÑáéíóúñ\s]');

  static const passwordPolicy =
      'La contraseña debe tener al menos 8 caracteres, una mayúscula, '
      'un número y un carácter especial.';

  static String? required(String? value, String campo) =>
      (value == null || value.trim().isEmpty) ? 'Ingresa $campo.' : null;

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ingresa tu correo electrónico.';
    return _email.hasMatch(v) ? null : 'Ingresa un correo electrónico válido.';
  }

  /// Teléfono opcional: vacío es válido.
  static String? optionalPhone(String? value) {
    final v = value?.replaceAll(RegExp(r'[\s-]'), '') ?? '';
    if (v.isEmpty) return null;
    return _telefono.hasMatch(v) ? null : 'Ingresa un teléfono válido.';
  }

  /// Misma política que el backend (RNF-05).
  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Ingresa una contraseña.';
    final valid =
        v.length >= 8 &&
        _mayuscula.hasMatch(v) &&
        _numero.hasMatch(v) &&
        _especial.hasMatch(v);
    return valid ? null : passwordPolicy;
  }

  static String? confirmPassword(String? value, String password) =>
      value == password ? null : 'Las contraseñas no coinciden.';

  static String? otp(String? value) =>
      _otp.hasMatch(value?.trim() ?? '') ? null : 'El código tiene 6 dígitos.';
}
