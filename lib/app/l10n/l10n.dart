import 'package:flutter/widgets.dart';
import 'package:sabor_politecnico/core/domain/tipo_cliente.dart';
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

  /// Tipo de cliente en el idioma de la app (`label` es el valor de la API).
  String clientType(TipoCliente tipo) => switch (tipo) {
    TipoCliente.estudiante => clientTypeStudent,
    TipoCliente.docente => clientTypeTeacher,
    TipoCliente.administrativo => clientTypeStaff,
    TipoCliente.externo => clientTypeExternal,
  };

  /// Para los `validator` de los formularios.
  String? validation(MessageCode? code) => code == null ? null : message(code);

  String message(MessageCode code) => switch (code) {
    MessageCode.enterIdentification => msgEnterIdentification,
    MessageCode.enterNames => msgEnterNames,
    MessageCode.enterSurnames => msgEnterSurnames,
    MessageCode.enterEmail => msgEnterEmail,
    MessageCode.invalidEmail => msgInvalidEmail,
    MessageCode.invalidPhone => msgInvalidPhone,
    MessageCode.chooseClientType => msgChooseClientType,
    MessageCode.enterPassword => msgEnterPassword,
    MessageCode.passwordPolicy => msgPasswordPolicy,
    MessageCode.passwordsDontMatch => msgPasswordsDontMatch,
    MessageCode.otpSixDigits => msgOtpSixDigits,
    MessageCode.enterLoginCredentials => msgEnterLoginCredentials,
    MessageCode.enterLoginIdentifier => msgEnterLoginIdentifier,
    MessageCode.enterLoginPassword => msgEnterLoginPassword,
    MessageCode.mustAcceptTerms => msgMustAcceptTerms,
    MessageCode.confirmWithPassword => msgConfirmWithPassword,
    MessageCode.cartEmpty => msgCartEmpty,
    MessageCode.staffNotAllowed => msgStaffNotAllowed,
    MessageCode.accountCreatedLoginManually => msgAccountCreatedLoginManually,
    MessageCode.biometricCancelled => msgBiometricCancelled,
    MessageCode.biometricFailed => msgBiometricFailed,
    MessageCode.biometricUnavailable => msgBiometricUnavailable,
    MessageCode.biometricRevoked => msgBiometricRevoked,
    MessageCode.network => msgNetwork,
    MessageCode.sessionExpired => msgSessionExpired,
    MessageCode.unexpected => msgUnexpected,
    MessageCode.unexpectedResponse => msgUnexpectedResponse,
  };
}
