import 'package:flutter/widgets.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/l10n/app_localizations.dart';

export 'package:sabor_politecnico/l10n/app_localizations.dart';

/// Idiomas de la app: español (por defecto) e inglés, según el dispositivo.
/// Los textos están en `lib/l10n/app_*.arb`; los mensajes del backend y los
/// textos legales llegan en español.
/// Español primero: es el idioma si el del dispositivo no está soportado.
const appLocales = [Locale('es'), Locale('en')];

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension AppLocalizationsMessages on AppLocalizations {
  /// Texto de un error: traducido si lo generó la app, o el del backend.
  String failure(Failure failure) =>
      failure.code == null ? failure.message : message(failure.code!);

  /// Para los `validator` de los formularios.
  String? validation(MessageCode? code) => code == null ? null : message(code);

  String message(MessageCode code) => switch (code) {
    MessageCode.enterIdentification => msgEnterIdentification,
    MessageCode.enterNames => msgEnterNames,
    MessageCode.enterSurnames => msgEnterSurnames,
    MessageCode.enterEmail => msgEnterEmail,
    MessageCode.invalidEmail => msgInvalidEmail,
    MessageCode.invalidPhone => msgInvalidPhone,
    MessageCode.enterPassword => msgEnterPassword,
    MessageCode.passwordPolicy => msgPasswordPolicy,
    MessageCode.passwordRequirementsUnmet => msgPasswordRequirementsUnmet,
    MessageCode.passwordsDontMatch => msgPasswordsDontMatch,
    MessageCode.otpSixDigits => msgOtpSixDigits,
    MessageCode.enterLoginCredentials => msgEnterLoginCredentials,
    MessageCode.enterLoginIdentifier => msgEnterLoginIdentifier,
    MessageCode.enterLoginPassword => msgEnterLoginPassword,
    MessageCode.mustAcceptTerms => msgMustAcceptTerms,
    MessageCode.confirmWithPassword => msgConfirmWithPassword,
    MessageCode.cartEmpty => msgCartEmpty,
    MessageCode.enterRestaurantName => msgEnterRestaurantName,
    MessageCode.enterBranchName => msgEnterBranchName,
    MessageCode.enterAddress => msgEnterAddress,
    MessageCode.enterAdminIdentification => msgEnterAdminIdentification,
    MessageCode.enterAdminNames => msgEnterAdminNames,
    MessageCode.enterAdminSurnames => msgEnterAdminSurnames,
    MessageCode.enterAdminEmail => msgEnterAdminEmail,
    MessageCode.invalidRuc => msgInvalidRuc,
    MessageCode.fieldTooLong => msgFieldTooLong,
    MessageCode.invalidLatitude => msgInvalidLatitude,
    MessageCode.invalidLongitude => msgInvalidLongitude,
    MessageCode.coordinatesTogether => msgCoordinatesTogether,
    MessageCode.pickupTooSoon => msgPickupTooSoon,
    MessageCode.pickupTooFar => msgPickupTooFar,
    MessageCode.pickupOutsideHours => msgPickupOutsideHours,
    MessageCode.pickupClosedNow => msgPickupClosedNow,
    MessageCode.pickupBranchPaused => msgPickupBranchPaused,
    MessageCode.pickupBeforePauseEnds => msgPickupBeforePauseEnds,
    MessageCode.pickupCodeRequired => msgPickupCodeRequired,
    MessageCode.reorderNothing => msgReorderNothing,
    MessageCode.enterAddressAlias => msgEnterAddressAlias,
    MessageCode.enterAddressStreet => msgEnterAddressStreet,
    MessageCode.addressAliasTooLong => msgAddressAliasTooLong,
    MessageCode.addressStreetTooLong => msgAddressStreetTooLong,
    MessageCode.addressReferenceTooLong => msgAddressReferenceTooLong,
    MessageCode.addressLocationRequired => msgAddressLocationRequired,
    MessageCode.deliveryAddressRequired => msgDeliveryAddressRequired,
    MessageCode.deliveryQuoteRequired => msgDeliveryQuoteRequired,
    MessageCode.deliveryUnavailable => msgDeliveryUnavailable,
    MessageCode.deliveryBranchClosed => msgDeliveryBranchClosed,
    MessageCode.deliveryBranchPaused => msgDeliveryBranchPaused,
    MessageCode.staffNotAllowed => msgStaffNotAllowed,
    MessageCode.orderChangeNotAllowed => msgOrderChangeNotAllowed,
    MessageCode.paymentReferenceRequired => msgPaymentReferenceRequired,
    MessageCode.accountCreatedLoginManually => msgAccountCreatedLoginManually,
    MessageCode.biometricCancelled => msgBiometricCancelled,
    MessageCode.biometricFailed => msgBiometricFailed,
    MessageCode.biometricUnavailable => msgBiometricUnavailable,
    MessageCode.biometricRevoked => msgBiometricRevoked,
    MessageCode.socialSignInFailed => msgSocialSignInFailed,
    MessageCode.socialSignInUnavailable => msgSocialSignInUnavailable,
    MessageCode.socialSessionLost => msgSocialSessionLost,
    MessageCode.network => msgNetwork,
    MessageCode.sessionExpired => msgSessionExpired,
    MessageCode.unexpected => msgUnexpected,
    MessageCode.unexpectedResponse => msgUnexpectedResponse,
  };
}
