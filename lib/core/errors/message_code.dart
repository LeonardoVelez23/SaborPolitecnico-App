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
  passwordRequirementsUnmet,
  passwordsDontMatch,
  otpSixDigits,
  enterLoginCredentials,
  enterLoginIdentifier,
  enterLoginPassword,
  mustAcceptTerms,
  confirmWithPassword,
  cartEmpty,
  enterRestaurantName,
  enterBranchName,
  enterAddress,
  enterAdminIdentification,
  enterAdminNames,
  enterAdminSurnames,
  enterAdminEmail,
  invalidRuc,
  fieldTooLong,
  invalidLatitude,
  invalidLongitude,
  coordinatesTogether,
  pickupTooSoon,
  pickupTooFar,
  pickupOutsideHours,
  pickupClosedNow,
  pickupBranchPaused,
  pickupBeforePauseEnds,
  pickupCodeRequired,
  reorderNothing,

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

  // Ingreso con Google (RF-49 a RF-51)
  socialSignInFailed,
  socialSignInUnavailable,
  socialSessionLost,

  // Red y servidor
  network,
  sessionExpired,
  unexpected,
  unexpectedResponse,
}
