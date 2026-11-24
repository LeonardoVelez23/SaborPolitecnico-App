/// Mensajes que genera la propia app (no el backend). Dart puro: `domain` y
/// `data` devuelven el código y la vista lo traduce al idioma del
/// dispositivo (`AppLocalizations`, ver `app/l10n/l10n.dart`).
enum MessageCode {
  // Validaciones de formularios
  enterIdentification,
  enterNames,
  enterSurnames,
  enterEmail,
  invalidEmail,
  invalidPhone,
  enterPassword,
  passwordPolicy,
  passwordsDontMatch,
  otpSixDigits,
  enterLoginCredentials,
  enterLoginIdentifier,
  enterLoginPassword,
  mustAcceptTerms,
  confirmWithPassword,
  cartEmpty,

  // Reglas de la app
  staffNotAllowed,
  orderChangeNotAllowed,
  paymentReferenceRequired,
  accountCreatedLoginManually,

  // Ingreso con huella o rostro
  biometricCancelled,
  biometricFailed,
  biometricUnavailable,
  biometricRevoked,

  // Red y servidor
  network,
  sessionExpired,
  unexpected,
  unexpectedResponse,
}
