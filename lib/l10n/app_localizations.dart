import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'SaborHub'**
  String get appTitle;

  /// No description provided for @pageNotFound.
  ///
  /// In es, this message translates to:
  /// **'Página no encontrada'**
  String get pageNotFound;

  /// No description provided for @navLocations.
  ///
  /// In es, this message translates to:
  /// **'Locales'**
  String get navLocations;

  /// No description provided for @navMenu.
  ///
  /// In es, this message translates to:
  /// **'Menú'**
  String get navMenu;

  /// No description provided for @navCart.
  ///
  /// In es, this message translates to:
  /// **'Carrito'**
  String get navCart;

  /// No description provided for @navOrders.
  ///
  /// In es, this message translates to:
  /// **'Mis pedidos'**
  String get navOrders;

  /// No description provided for @navOrdersTab.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get navOrdersTab;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @loadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar'**
  String get loadError;

  /// No description provided for @viewMenu.
  ///
  /// In es, this message translates to:
  /// **'Ver menú'**
  String get viewMenu;

  /// No description provided for @login.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres cerrar tu sesión en este dispositivo?'**
  String get logoutConfirm;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccount;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @loginWelcome.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido de nuevo!'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión con tu cuenta de SaborHub.'**
  String get loginSubtitle;

  /// No description provided for @loginSessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión expiró por seguridad. Vuelve a iniciar sesión.'**
  String get loginSessionExpired;

  /// No description provided for @loginIdentifier.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico o identificación'**
  String get loginIdentifier;

  /// No description provided for @loginIdentifierHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: ana@correo.com o 1312345678'**
  String get loginIdentifierHint;

  /// No description provided for @loginForgot.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get loginForgot;

  /// No description provided for @loginNoAccount.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta?'**
  String get loginNoAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Regístrate para pedir desde la app.'**
  String get registerSubtitle;

  /// No description provided for @registerIdentification.
  ///
  /// In es, this message translates to:
  /// **'Identificación (cédula o pasaporte)'**
  String get registerIdentification;

  /// No description provided for @registerNames.
  ///
  /// In es, this message translates to:
  /// **'Nombres'**
  String get registerNames;

  /// No description provided for @registerSurnames.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get registerSurnames;

  /// No description provided for @registerPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (opcional)'**
  String get registerPhone;

  /// No description provided for @registerHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get registerHaveAccount;

  /// No description provided for @registerSignIn.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get registerSignIn;

  /// No description provided for @registerTermsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los términos y condiciones.'**
  String get registerTermsLoadError;

  /// No description provided for @registerAccept.
  ///
  /// In es, this message translates to:
  /// **'Leí y acepto los términos y condiciones y la política de protección de datos personales.'**
  String get registerAccept;

  /// No description provided for @registerViewTerms.
  ///
  /// In es, this message translates to:
  /// **'Ver términos'**
  String get registerViewTerms;

  /// No description provided for @registerViewPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Ver política de datos'**
  String get registerViewPrivacy;

  /// No description provided for @recoverTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get recoverTitle;

  /// No description provided for @recoverIntro.
  ///
  /// In es, this message translates to:
  /// **'Escribe el correo de tu cuenta y te enviaremos un código para crear una contraseña nueva.'**
  String get recoverIntro;

  /// No description provided for @recoverSendCode.
  ///
  /// In es, this message translates to:
  /// **'Enviar código'**
  String get recoverSendCode;

  /// No description provided for @recoverCodeSentTo.
  ///
  /// In es, this message translates to:
  /// **'Código enviado a {email}'**
  String recoverCodeSentTo(String email);

  /// No description provided for @recoverChangeEmail.
  ///
  /// In es, this message translates to:
  /// **'Cambiar correo'**
  String get recoverChangeEmail;

  /// No description provided for @recoverCodeLabel.
  ///
  /// In es, this message translates to:
  /// **'Código de 6 dígitos'**
  String get recoverCodeLabel;

  /// No description provided for @recoverNewPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña nueva'**
  String get recoverNewPassword;

  /// No description provided for @recoverChangePassword.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get recoverChangePassword;

  /// No description provided for @recoverResend.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código'**
  String get recoverResend;

  /// No description provided for @recoverDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña se cambió'**
  String get recoverDoneTitle;

  /// No description provided for @recoverDoneMessage.
  ///
  /// In es, this message translates to:
  /// **'Ya puedes iniciar sesión con tu contraseña nueva.'**
  String get recoverDoneMessage;

  /// No description provided for @recoverCodeSent.
  ///
  /// In es, this message translates to:
  /// **'Si el correo está registrado, te enviamos un código de 6 dígitos. Vence en 15 minutos.'**
  String get recoverCodeSent;

  /// No description provided for @menuEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'El menú está vacío'**
  String get menuEmptyTitle;

  /// No description provided for @menuEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Vuelve más tarde para ver los productos del día.'**
  String get menuEmptyMessage;

  /// No description provided for @menuAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get menuAll;

  /// No description provided for @productLeft.
  ///
  /// In es, this message translates to:
  /// **'Quedan {count}'**
  String productLeft(int count);

  /// No description provided for @productAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get productAvailable;

  /// No description provided for @productSoldOut.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get productSoldOut;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu carrito está vacío'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Agrega productos desde el menú para hacer tu pedido.'**
  String get cartEmptyMessage;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes pedidos'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando hagas un pedido podrás seguir aquí su estado.'**
  String get ordersEmptyMessage;

  /// No description provided for @profileYourAccount.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta'**
  String get profileYourAccount;

  /// No description provided for @profilePrivacy.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y datos'**
  String get profilePrivacy;

  /// No description provided for @profilePrivacySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descargar mis datos o eliminar la cuenta'**
  String get profilePrivacySubtitle;

  /// No description provided for @profileLegalInfo.
  ///
  /// In es, this message translates to:
  /// **'Información legal'**
  String get profileLegalInfo;

  /// No description provided for @legalTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get legalTerms;

  /// No description provided for @legalPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Política de protección de datos'**
  String get legalPrivacy;

  /// No description provided for @legalPrivacyShort.
  ///
  /// In es, this message translates to:
  /// **'Protección de datos'**
  String get legalPrivacyShort;

  /// No description provided for @legalVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión del {version}'**
  String legalVersion(String version);

  /// No description provided for @legalSpanishOnly.
  ///
  /// In es, this message translates to:
  /// **''**
  String get legalSpanishOnly;

  /// No description provided for @privacyDataHeader.
  ///
  /// In es, this message translates to:
  /// **'Datos que guardamos de ti'**
  String get privacyDataHeader;

  /// No description provided for @privacyName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get privacyName;

  /// No description provided for @privacyIdentification.
  ///
  /// In es, this message translates to:
  /// **'Identificación'**
  String get privacyIdentification;

  /// No description provided for @privacyEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get privacyEmail;

  /// No description provided for @privacyPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get privacyPhone;

  /// No description provided for @privacyClientType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de cliente'**
  String get privacyClientType;

  /// No description provided for @privacyCreated.
  ///
  /// In es, this message translates to:
  /// **'Cuenta creada'**
  String get privacyCreated;

  /// No description provided for @privacyOrders.
  ///
  /// In es, this message translates to:
  /// **'Pedidos registrados'**
  String get privacyOrders;

  /// No description provided for @privacyTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos aceptados'**
  String get privacyTerms;

  /// No description provided for @privacyNotRegistered.
  ///
  /// In es, this message translates to:
  /// **'No registrado'**
  String get privacyNotRegistered;

  /// No description provided for @privacyNoRecord.
  ///
  /// In es, this message translates to:
  /// **'Sin registro'**
  String get privacyNoRecord;

  /// No description provided for @privacyTermsVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}'**
  String privacyTermsVersion(String version);

  /// No description provided for @privacyTermsVersionOn.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}, el {date}'**
  String privacyTermsVersionOn(String version, String date);

  /// No description provided for @privacyContact.
  ///
  /// In es, this message translates to:
  /// **'Para corregir algún dato o ejercer otro de tus derechos, escríbenos (ver la política de protección de datos).'**
  String get privacyContact;

  /// No description provided for @privacyDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar mis datos'**
  String get privacyDownload;

  /// No description provided for @privacyShareSubject.
  ///
  /// In es, this message translates to:
  /// **'Mis datos de SaborHub'**
  String get privacyShareSubject;

  /// No description provided for @privacyViewPolicy.
  ///
  /// In es, this message translates to:
  /// **'Ver política de protección de datos'**
  String get privacyViewPolicy;

  /// No description provided for @privacyDeleteHeader.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get privacyDeleteHeader;

  /// No description provided for @privacyDeleteExplain.
  ///
  /// In es, this message translates to:
  /// **'Se borran tu identificación, nombres, correo, teléfono y contraseña, y no podrás volver a entrar con esta cuenta. Tus pedidos se conservan sin datos que te identifiquen. No se puede deshacer.'**
  String get privacyDeleteExplain;

  /// No description provided for @privacyDeleteButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar mi cuenta'**
  String get privacyDeleteButton;

  /// No description provided for @privacyDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar tu cuenta?'**
  String get privacyDeleteTitle;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer. Escribe tu contraseña para confirmar.'**
  String get privacyDeleteBody;

  /// No description provided for @privacyDeleted.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta y tus datos personales se eliminaron.'**
  String get privacyDeleted;

  /// No description provided for @msgEnterIdentification.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu identificación.'**
  String get msgEnterIdentification;

  /// No description provided for @msgEnterNames.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tus nombres.'**
  String get msgEnterNames;

  /// No description provided for @msgEnterSurnames.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tus apellidos.'**
  String get msgEnterSurnames;

  /// No description provided for @msgEnterEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo electrónico.'**
  String get msgEnterEmail;

  /// No description provided for @msgInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo electrónico válido.'**
  String get msgInvalidEmail;

  /// No description provided for @msgInvalidPhone.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un teléfono válido.'**
  String get msgInvalidPhone;

  /// No description provided for @msgEnterPassword.
  ///
  /// In es, this message translates to:
  /// **'Ingresa una contraseña.'**
  String get msgEnterPassword;

  /// No description provided for @msgPasswordPolicy.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 8 caracteres, una mayúscula, un número y un carácter especial.'**
  String get msgPasswordPolicy;

  /// No description provided for @msgPasswordsDontMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get msgPasswordsDontMatch;

  /// No description provided for @msgOtpSixDigits.
  ///
  /// In es, this message translates to:
  /// **'El código tiene 6 dígitos.'**
  String get msgOtpSixDigits;

  /// No description provided for @msgEnterLoginCredentials.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo o identificación y tu contraseña.'**
  String get msgEnterLoginCredentials;

  /// No description provided for @msgEnterLoginIdentifier.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo o identificación.'**
  String get msgEnterLoginIdentifier;

  /// No description provided for @msgEnterLoginPassword.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña.'**
  String get msgEnterLoginPassword;

  /// No description provided for @msgMustAcceptTerms.
  ///
  /// In es, this message translates to:
  /// **'Debes aceptar los términos y condiciones y la política de protección de datos.'**
  String get msgMustAcceptTerms;

  /// No description provided for @msgConfirmWithPassword.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña para confirmar.'**
  String get msgConfirmWithPassword;

  /// No description provided for @msgStaffNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'Esta app es para clientes. El personal del restaurante debe usar el módulo de administración.'**
  String get msgStaffNotAllowed;

  /// No description provided for @msgAccountCreatedLoginManually.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta se creó. Inicia sesión con tu correo y contraseña.'**
  String get msgAccountCreatedLoginManually;

  /// No description provided for @msgBiometricCancelled.
  ///
  /// In es, this message translates to:
  /// **'Se canceló la verificación.'**
  String get msgBiometricCancelled;

  /// No description provided for @msgBiometricFailed.
  ///
  /// In es, this message translates to:
  /// **'No pudimos verificar tu huella o rostro. Inténtalo de nuevo o usa tu contraseña.'**
  String get msgBiometricFailed;

  /// No description provided for @msgBiometricUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Tu teléfono no tiene huella ni rostro configurados para desbloquear.'**
  String get msgBiometricUnavailable;

  /// No description provided for @msgBiometricRevoked.
  ///
  /// In es, this message translates to:
  /// **'El ingreso con huella o rostro ya no es válido. Inicia sesión con tu contraseña para volver a activarlo.'**
  String get msgBiometricRevoked;

  /// No description provided for @loginBiometric.
  ///
  /// In es, this message translates to:
  /// **'Ingresar con huella o rostro'**
  String get loginBiometric;

  /// No description provided for @biometricLoginReason.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu identidad para ingresar a SaborHub'**
  String get biometricLoginReason;

  /// No description provided for @biometricEnableReason.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu identidad para activar el ingreso con huella o rostro'**
  String get biometricEnableReason;

  /// No description provided for @profileBiometricEnabled.
  ///
  /// In es, this message translates to:
  /// **'Ingreso con huella o rostro activado.'**
  String get profileBiometricEnabled;

  /// No description provided for @biometricOfferTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Activar el inicio con huella o rostro?'**
  String get biometricOfferTitle;

  /// No description provided for @biometricOfferMessage.
  ///
  /// In es, this message translates to:
  /// **'La próxima vez entrarás sin escribir tu contraseña. Tu huella o rostro no salen del teléfono.'**
  String get biometricOfferMessage;

  /// No description provided for @biometricOfferAccept.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get biometricOfferAccept;

  /// No description provided for @biometricOfferDecline.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get biometricOfferDecline;

  /// No description provided for @profileBiometricReset.
  ///
  /// In es, this message translates to:
  /// **'Restablecer huella o rostro'**
  String get profileBiometricReset;

  /// No description provided for @profileBiometricResetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Quita el ingreso con huella de este teléfono, por ejemplo para usarlo con otra cuenta.'**
  String get profileBiometricResetSubtitle;

  /// No description provided for @profileBiometricResetTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Restablecer huella o rostro?'**
  String get profileBiometricResetTitle;

  /// No description provided for @profileBiometricResetMessage.
  ///
  /// In es, this message translates to:
  /// **'Se quitará el ingreso con huella o rostro de este teléfono. La próxima cuenta que ingrese con contraseña podrá activarlo.'**
  String get profileBiometricResetMessage;

  /// No description provided for @profileBiometricResetConfirm.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get profileBiometricResetConfirm;

  /// No description provided for @profileBiometricResetDone.
  ///
  /// In es, this message translates to:
  /// **'Listo. Al ingresar con contraseña te ofreceremos activarlo de nuevo.'**
  String get profileBiometricResetDone;

  /// No description provided for @msgNetwork.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu internet e inténtalo de nuevo.'**
  String get msgNetwork;

  /// No description provided for @msgSessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión expiró. Inicia sesión nuevamente.'**
  String get msgSessionExpired;

  /// No description provided for @msgUnexpected.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado. Inténtalo de nuevo.'**
  String get msgUnexpected;

  /// No description provided for @msgUnexpectedResponse.
  ///
  /// In es, this message translates to:
  /// **'Respuesta inesperada del servidor.'**
  String get msgUnexpectedResponse;

  /// No description provided for @cartAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get cartAdd;

  /// No description provided for @cartIncrease.
  ///
  /// In es, this message translates to:
  /// **'Agregar una unidad'**
  String get cartIncrease;

  /// No description provided for @cartDecrease.
  ///
  /// In es, this message translates to:
  /// **'Quitar una unidad'**
  String get cartDecrease;

  /// No description provided for @cartRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar del carrito'**
  String get cartRemove;

  /// No description provided for @cartModeTitle.
  ///
  /// In es, this message translates to:
  /// **'Modalidad'**
  String get cartModeTitle;

  /// No description provided for @cartModeOnline.
  ///
  /// In es, this message translates to:
  /// **'Para retirar'**
  String get cartModeOnline;

  /// No description provided for @cartModeInPerson.
  ///
  /// In es, this message translates to:
  /// **'Consumir aquí'**
  String get cartModeInPerson;

  /// No description provided for @cartTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get cartTotal;

  /// No description provided for @cartTotalNote.
  ///
  /// In es, this message translates to:
  /// **'El total final lo calcula el restaurante con los precios vigentes. Puedes pagar con tarjeta desde el detalle del pedido o en la caja del restaurante.'**
  String get cartTotalNote;

  /// No description provided for @cartPlaceOrder.
  ///
  /// In es, this message translates to:
  /// **'Hacer pedido'**
  String get cartPlaceOrder;

  /// No description provided for @cartOrderPlaced.
  ///
  /// In es, this message translates to:
  /// **'Pedido #{id} enviado.'**
  String cartOrderPlaced(int id);

  /// No description provided for @cartMaxReached.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} unidades'**
  String cartMaxReached(int max);

  /// No description provided for @cartClear.
  ///
  /// In es, this message translates to:
  /// **'Vaciar carrito'**
  String get cartClear;

  /// No description provided for @cartClearConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar todos los productos del carrito?'**
  String get cartClearConfirm;

  /// No description provided for @msgCartEmpty.
  ///
  /// In es, this message translates to:
  /// **'Tu carrito está vacío.'**
  String get msgCartEmpty;

  /// No description provided for @orderNumber.
  ///
  /// In es, this message translates to:
  /// **'Pedido #{id}'**
  String orderNumber(int id);

  /// No description provided for @orderItems.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 producto} other{{count} productos}}'**
  String orderItems(int count);

  /// No description provided for @orderStatusSolicitado.
  ///
  /// In es, this message translates to:
  /// **'Solicitado'**
  String get orderStatusSolicitado;

  /// No description provided for @orderStatusConfirmado.
  ///
  /// In es, this message translates to:
  /// **'Confirmado'**
  String get orderStatusConfirmado;

  /// No description provided for @orderStatusEnPreparacion.
  ///
  /// In es, this message translates to:
  /// **'En preparación'**
  String get orderStatusEnPreparacion;

  /// No description provided for @orderStatusListo.
  ///
  /// In es, this message translates to:
  /// **'Listo para retirar'**
  String get orderStatusListo;

  /// No description provided for @orderStatusEntregado.
  ///
  /// In es, this message translates to:
  /// **'Entregado'**
  String get orderStatusEntregado;

  /// No description provided for @orderStatusCancelado.
  ///
  /// In es, this message translates to:
  /// **'Cancelado'**
  String get orderStatusCancelado;

  /// No description provided for @orderInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get orderInProgress;

  /// No description provided for @orderHistory.
  ///
  /// In es, this message translates to:
  /// **'Anteriores'**
  String get orderHistory;

  /// No description provided for @orderProducts.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get orderProducts;

  /// No description provided for @orderPayment.
  ///
  /// In es, this message translates to:
  /// **'Pago'**
  String get orderPayment;

  /// No description provided for @orderNoPayment.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay un pago registrado.'**
  String get orderNoPayment;

  /// No description provided for @orderPayCard.
  ///
  /// In es, this message translates to:
  /// **'Pagar {amount} con tarjeta'**
  String orderPayCard(String amount);

  /// No description provided for @orderPayCardHint.
  ///
  /// In es, this message translates to:
  /// **'Pagas en la página segura de Payphone: la app no ve los datos de tu tarjeta.'**
  String get orderPayCardHint;

  /// No description provided for @orderPayOpenError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la página de pago.'**
  String get orderPayOpenError;

  /// No description provided for @paymentPendiente.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get paymentPendiente;

  /// No description provided for @paymentAprobado.
  ///
  /// In es, this message translates to:
  /// **'Aprobado'**
  String get paymentAprobado;

  /// No description provided for @paymentRechazado.
  ///
  /// In es, this message translates to:
  /// **'Rechazado'**
  String get paymentRechazado;

  /// No description provided for @paymentReembolsado.
  ///
  /// In es, this message translates to:
  /// **'Reembolsado'**
  String get paymentReembolsado;

  /// No description provided for @paymentEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get paymentEfectivo;

  /// No description provided for @paymentTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get paymentTarjeta;

  /// No description provided for @paymentTransferencia.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get paymentTransferencia;

  /// No description provided for @paymentResultTitle.
  ///
  /// In es, this message translates to:
  /// **'Resultado del pago'**
  String get paymentResultTitle;

  /// No description provided for @paymentResultChecking.
  ///
  /// In es, this message translates to:
  /// **'Verificando el pago…'**
  String get paymentResultChecking;

  /// No description provided for @paymentResultApproved.
  ///
  /// In es, this message translates to:
  /// **'¡Pago aprobado!'**
  String get paymentResultApproved;

  /// No description provided for @paymentResultPending.
  ///
  /// In es, this message translates to:
  /// **'Pago pendiente'**
  String get paymentResultPending;

  /// No description provided for @paymentResultRejected.
  ///
  /// In es, this message translates to:
  /// **'Pago rechazado'**
  String get paymentResultRejected;

  /// No description provided for @paymentResultRefunded.
  ///
  /// In es, this message translates to:
  /// **'Pago reembolsado'**
  String get paymentResultRefunded;

  /// No description provided for @paymentResultNone.
  ///
  /// In es, this message translates to:
  /// **'No se registró el pago'**
  String get paymentResultNone;

  /// No description provided for @paymentResultNoneMessage.
  ///
  /// In es, this message translates to:
  /// **'Si cancelaste o cerraste la página de Payphone antes de terminar, no se hizo ningún cobro. Puedes intentarlo de nuevo desde el pedido.'**
  String get paymentResultNoneMessage;

  /// No description provided for @paymentResultViewOrder.
  ///
  /// In es, this message translates to:
  /// **'Ver pedido'**
  String get paymentResultViewOrder;

  /// No description provided for @paymentAmount.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get paymentAmount;

  /// No description provided for @paymentReference.
  ///
  /// In es, this message translates to:
  /// **'Referencia'**
  String get paymentReference;

  /// No description provided for @paymentNoReference.
  ///
  /// In es, this message translates to:
  /// **'Sin referencia'**
  String get paymentNoReference;

  /// No description provided for @paymentStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get paymentStatus;

  /// No description provided for @paymentMethod.
  ///
  /// In es, this message translates to:
  /// **'Método'**
  String get paymentMethod;

  /// No description provided for @paymentDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get paymentDate;

  /// No description provided for @paymentOrder.
  ///
  /// In es, this message translates to:
  /// **'Pedido'**
  String get paymentOrder;

  /// No description provided for @orderCancelledInfo.
  ///
  /// In es, this message translates to:
  /// **'El restaurante canceló este pedido. Si ya estaba pagado, el pago se marca como reembolsado.'**
  String get orderCancelledInfo;

  /// No description provided for @orderChangesHint.
  ///
  /// In es, this message translates to:
  /// **'Para cambiar o cancelar el pedido, acércate a la caja del restaurante.'**
  String get orderChangesHint;

  /// No description provided for @orderLiveHint.
  ///
  /// In es, this message translates to:
  /// **'Se actualiza automáticamente.'**
  String get orderLiveHint;

  /// No description provided for @orderNotFound.
  ///
  /// In es, this message translates to:
  /// **'No encontramos este pedido.'**
  String get orderNotFound;

  /// No description provided for @profileEditData.
  ///
  /// In es, this message translates to:
  /// **'Editar mis datos'**
  String get profileEditData;

  /// No description provided for @profileEditSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Nombres, apellidos y teléfono'**
  String get profileEditSubtitle;

  /// No description provided for @profileChangePassword.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get profileChangePassword;

  /// No description provided for @profileChangePasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con un código enviado a tu correo'**
  String get profileChangePasswordSubtitle;

  /// No description provided for @profileChangePhoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto de perfil'**
  String get profileChangePhoto;

  /// No description provided for @profilePhotoTake.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get profilePhotoTake;

  /// No description provided for @profilePhotoChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get profilePhotoChoose;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get profilePhotoRemove;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In es, this message translates to:
  /// **'Foto de perfil actualizada'**
  String get profilePhotoUpdated;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In es, this message translates to:
  /// **'Foto de perfil eliminada'**
  String get profilePhotoRemoved;

  /// No description provided for @profilePhotoHint.
  ///
  /// In es, this message translates to:
  /// **'Solo tú ves tu foto en la app. Puedes quitarla cuando quieras.'**
  String get profilePhotoHint;

  /// No description provided for @profileSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In es, this message translates to:
  /// **'Datos guardados'**
  String get profileSaved;

  /// No description provided for @profileFixedFields.
  ///
  /// In es, this message translates to:
  /// **'La identificación y el correo identifican tu cuenta y no se pueden cambiar.'**
  String get profileFixedFields;

  /// No description provided for @profilePasswordIntro.
  ///
  /// In es, this message translates to:
  /// **'Te enviaremos un código de 6 dígitos a {email} para confirmar que eres tú.'**
  String profilePasswordIntro(String email);

  /// No description provided for @profilePasswordChanged.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada'**
  String get profilePasswordChanged;

  /// No description provided for @profileLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar tu perfil'**
  String get profileLoadError;

  /// No description provided for @paymentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis pagos'**
  String get paymentsTitle;

  /// No description provided for @profilePaymentsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de pagos de tus pedidos'**
  String get profilePaymentsSubtitle;

  /// No description provided for @paymentsMonthTotal.
  ///
  /// In es, this message translates to:
  /// **'Pagado este mes'**
  String get paymentsMonthTotal;

  /// No description provided for @paymentsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes pagos'**
  String get paymentsEmptyTitle;

  /// No description provided for @paymentsEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando pagues un pedido, aparecerá aquí.'**
  String get paymentsEmptyMessage;

  /// No description provided for @branchesTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige dónde pedir'**
  String get branchesTitle;

  /// No description provided for @branchOpen.
  ///
  /// In es, this message translates to:
  /// **'Abierta'**
  String get branchOpen;

  /// No description provided for @branchClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrada'**
  String get branchClosed;

  /// No description provided for @branchSelected.
  ///
  /// In es, this message translates to:
  /// **'Elegida'**
  String get branchSelected;

  /// No description provided for @branchesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay restaurantes disponibles'**
  String get branchesEmptyTitle;

  /// No description provided for @branchesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a intentarlo más tarde.'**
  String get branchesEmptyMessage;

  /// No description provided for @branchChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de sucursal'**
  String get branchChange;

  /// No description provided for @branchClosedNotice.
  ///
  /// In es, this message translates to:
  /// **'Esta sucursal está cerrada ahora. Puedes ver el menú, pero no recibirá pedidos hasta que abra.'**
  String get branchClosedNotice;

  /// No description provided for @branchSwitchTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cambiar de sucursal?'**
  String get branchSwitchTitle;

  /// No description provided for @branchSwitchMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu carrito tiene productos de otra sucursal. Si cambias, se vaciará.'**
  String get branchSwitchMessage;

  /// No description provided for @branchSwitchConfirm.
  ///
  /// In es, this message translates to:
  /// **'Cambiar y vaciar'**
  String get branchSwitchConfirm;

  /// No description provided for @branchDistanceKm.
  ///
  /// In es, this message translates to:
  /// **'a {km} km'**
  String branchDistanceKm(String km);

  /// No description provided for @branchDistanceMeters.
  ///
  /// In es, this message translates to:
  /// **'a {meters} m'**
  String branchDistanceMeters(int meters);

  /// No description provided for @locationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Locales'**
  String get locationsTitle;

  /// No description provided for @locationOpen.
  ///
  /// In es, this message translates to:
  /// **'Abierto'**
  String get locationOpen;

  /// No description provided for @locationClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get locationClosed;

  /// No description provided for @locationNearest.
  ///
  /// In es, this message translates to:
  /// **'Más cercano'**
  String get locationNearest;

  /// No description provided for @locationChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir'**
  String get locationChoose;

  /// No description provided for @locationDirections.
  ///
  /// In es, this message translates to:
  /// **'Cómo llegar'**
  String get locationDirections;

  /// No description provided for @locationReviews.
  ///
  /// In es, this message translates to:
  /// **'Ver reseñas en Google'**
  String get locationReviews;

  /// No description provided for @orderReviewTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te fue?'**
  String get orderReviewTitle;

  /// No description provided for @orderReviewBody.
  ///
  /// In es, this message translates to:
  /// **'Deja tu reseña en Google'**
  String get orderReviewBody;

  /// No description provided for @orderReviewAction.
  ///
  /// In es, this message translates to:
  /// **'Escribir reseña'**
  String get orderReviewAction;

  /// No description provided for @reviewOpenError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir Google.'**
  String get reviewOpenError;

  /// No description provided for @locationsMapSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Mapa sin locales con ubicación} =1{Mapa con 1 local} other{Mapa con {count} locales}}'**
  String locationsMapSummary(int count);

  /// No description provided for @locationsMapOffline.
  ///
  /// In es, this message translates to:
  /// **'Mapa sin conexión'**
  String get locationsMapOffline;

  /// No description provided for @locationsOpenMapError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la aplicación de mapas.'**
  String get locationsOpenMapError;

  /// No description provided for @msgOrderChangeNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'No puedes hacer este cambio en el pedido.'**
  String get msgOrderChangeNotAllowed;

  /// No description provided for @msgPaymentReferenceRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe el número de referencia del pago.'**
  String get msgPaymentReferenceRequired;

  /// No description provided for @staffNavOrders.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get staffNavOrders;

  /// No description provided for @staffNavKitchen.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get staffNavKitchen;

  /// No description provided for @staffNavReady.
  ///
  /// In es, this message translates to:
  /// **'Listos'**
  String get staffNavReady;

  /// No description provided for @staffNavTables.
  ///
  /// In es, this message translates to:
  /// **'Mesas'**
  String get staffNavTables;

  /// No description provided for @staffBoardTitle.
  ///
  /// In es, this message translates to:
  /// **'Pedidos en curso'**
  String get staffBoardTitle;

  /// No description provided for @staffBoardEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay pedidos en curso'**
  String get staffBoardEmpty;

  /// No description provided for @staffKitchenTitle.
  ///
  /// In es, this message translates to:
  /// **'Cocina'**
  String get staffKitchenTitle;

  /// No description provided for @staffKitchenEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay pedidos por preparar'**
  String get staffKitchenEmpty;

  /// No description provided for @staffReadyTitle.
  ///
  /// In es, this message translates to:
  /// **'Listos para servir'**
  String get staffReadyTitle;

  /// No description provided for @staffReadyEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay pedidos listos para servir'**
  String get staffReadyEmpty;

  /// No description provided for @staffTablesTitle.
  ///
  /// In es, this message translates to:
  /// **'Mesas'**
  String get staffTablesTitle;

  /// No description provided for @staffTablesEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay mesas activas'**
  String get staffTablesEmpty;

  /// No description provided for @staffTablesEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'Las mesas se crean desde el panel web.'**
  String get staffTablesEmptyHint;

  /// No description provided for @staffTableFree.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get staffTableFree;

  /// No description provided for @staffTableBusy.
  ///
  /// In es, this message translates to:
  /// **'Ocupada'**
  String get staffTableBusy;

  /// No description provided for @staffTableOpenOrders.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 pedido abierto} other{{count} pedidos abiertos}}'**
  String staffTableOpenOrders(int count);

  /// No description provided for @staffTablePending.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar: {amount}'**
  String staffTablePending(String amount);

  /// No description provided for @staffTableEmpty.
  ///
  /// In es, this message translates to:
  /// **'Esta mesa no tiene pedidos abiertos'**
  String get staffTableEmpty;

  /// No description provided for @staffTableFallbackName.
  ///
  /// In es, this message translates to:
  /// **'Mesa {id}'**
  String staffTableFallbackName(int id);

  /// No description provided for @staffNewRound.
  ///
  /// In es, this message translates to:
  /// **'Nueva ronda'**
  String get staffNewRound;

  /// No description provided for @staffTakeOrderTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva ronda · {table}'**
  String staffTakeOrderTitle(String table);

  /// No description provided for @staffMenuEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay productos disponibles en esta sucursal'**
  String get staffMenuEmpty;

  /// No description provided for @staffSendToKitchen.
  ///
  /// In es, this message translates to:
  /// **'Enviar a cocina'**
  String get staffSendToKitchen;

  /// No description provided for @staffRoundSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin productos} =1{1 producto} other{{count} productos}} · {total}'**
  String staffRoundSummary(int count, String total);

  /// No description provided for @staffRoundSent.
  ///
  /// In es, this message translates to:
  /// **'Ronda enviada a cocina'**
  String get staffRoundSent;

  /// No description provided for @staffAddOne.
  ///
  /// In es, this message translates to:
  /// **'Agregar {product}'**
  String staffAddOne(String product);

  /// No description provided for @staffRemoveOne.
  ///
  /// In es, this message translates to:
  /// **'Quitar {product}'**
  String staffRemoveOne(String product);

  /// No description provided for @staffQuantityOf.
  ///
  /// In es, this message translates to:
  /// **'{count} de {product}'**
  String staffQuantityOf(int count, String product);

  /// No description provided for @staffOrderNumber.
  ///
  /// In es, this message translates to:
  /// **'Pedido #{id}'**
  String staffOrderNumber(int id);

  /// No description provided for @staffOnline.
  ///
  /// In es, this message translates to:
  /// **'En línea'**
  String get staffOnline;

  /// No description provided for @staffCounter.
  ///
  /// In es, this message translates to:
  /// **'En caja'**
  String get staffCounter;

  /// No description provided for @staffFinalConsumer.
  ///
  /// In es, this message translates to:
  /// **'Consumidor final'**
  String get staffFinalConsumer;

  /// No description provided for @staffElapsedNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get staffElapsedNow;

  /// No description provided for @staffElapsedMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String staffElapsedMinutes(int minutes);

  /// No description provided for @staffElapsedHours.
  ///
  /// In es, this message translates to:
  /// **'{hours} h {minutes} min'**
  String staffElapsedHours(int hours, int minutes);

  /// No description provided for @staffStatusReady.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get staffStatusReady;

  /// No description provided for @staffPaid.
  ///
  /// In es, this message translates to:
  /// **'Cobrado'**
  String get staffPaid;

  /// No description provided for @staffUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar'**
  String get staffUnpaid;

  /// No description provided for @staffActionConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get staffActionConfirm;

  /// No description provided for @staffActionStartPreparing.
  ///
  /// In es, this message translates to:
  /// **'Iniciar preparación'**
  String get staffActionStartPreparing;

  /// No description provided for @staffActionReady.
  ///
  /// In es, this message translates to:
  /// **'Marcar listo'**
  String get staffActionReady;

  /// No description provided for @staffActionDeliver.
  ///
  /// In es, this message translates to:
  /// **'Entregar'**
  String get staffActionDeliver;

  /// No description provided for @staffActionCharge.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get staffActionCharge;

  /// No description provided for @staffActionCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar pedido'**
  String get staffActionCancel;

  /// No description provided for @staffCancelTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar el pedido #{id}?'**
  String staffCancelTitle(int id);

  /// No description provided for @staffCancelMessage.
  ///
  /// In es, this message translates to:
  /// **'Se devuelve el stock y, si tenía un pago, se anula. No se puede deshacer.'**
  String get staffCancelMessage;

  /// No description provided for @staffCancelKeep.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get staffCancelKeep;

  /// No description provided for @staffCancelConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, cancelar'**
  String get staffCancelConfirm;

  /// No description provided for @staffChargeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cobrar pedido #{id}'**
  String staffChargeTitle(int id);

  /// No description provided for @staffChargeMethod.
  ///
  /// In es, this message translates to:
  /// **'Método de pago'**
  String get staffChargeMethod;

  /// No description provided for @staffChargeReference.
  ///
  /// In es, this message translates to:
  /// **'Número de referencia'**
  String get staffChargeReference;

  /// No description provided for @staffChargeReferenceOptional.
  ///
  /// In es, this message translates to:
  /// **'Número de referencia (opcional)'**
  String get staffChargeReferenceOptional;

  /// No description provided for @staffChargeConfirm.
  ///
  /// In es, this message translates to:
  /// **'Registrar cobro de {amount}'**
  String staffChargeConfirm(String amount);

  /// No description provided for @staffCharged.
  ///
  /// In es, this message translates to:
  /// **'Cobro registrado'**
  String get staffCharged;

  /// No description provided for @staffRoleAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administrador de sucursal'**
  String get staffRoleAdmin;

  /// No description provided for @staffRoleCajero.
  ///
  /// In es, this message translates to:
  /// **'Cajero'**
  String get staffRoleCajero;

  /// No description provided for @staffRoleEmpleado.
  ///
  /// In es, this message translates to:
  /// **'Empleado'**
  String get staffRoleEmpleado;

  /// No description provided for @staffRoleCocinero.
  ///
  /// In es, this message translates to:
  /// **'Cocinero'**
  String get staffRoleCocinero;

  /// No description provided for @staffRoleMesero.
  ///
  /// In es, this message translates to:
  /// **'Mesero'**
  String get staffRoleMesero;

  /// No description provided for @staffBranch.
  ///
  /// In es, this message translates to:
  /// **'Sucursal #{id}'**
  String staffBranch(int id);

  /// No description provided for @staffNoBranchTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin sucursal asignada'**
  String get staffNoBranchTitle;

  /// No description provided for @staffNoBranchMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu usuario no tiene sucursal asignada; usa el panel web.'**
  String get staffNoBranchMessage;

  /// No description provided for @staffProfileHint.
  ///
  /// In es, this message translates to:
  /// **'Para cambiar tus datos o tu contraseña, usa el panel web.'**
  String get staffProfileHint;

  /// No description provided for @menuCategoryEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin productos en esta categoría'**
  String get menuCategoryEmptyTitle;

  /// No description provided for @menuCategoryEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otra categoría o mira todo el menú.'**
  String get menuCategoryEmptyMessage;

  /// No description provided for @menuShowAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get menuShowAll;

  /// No description provided for @passwordNoEmail.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tu correo. Reintenta para recibir el código.'**
  String get passwordNoEmail;

  /// No description provided for @orderStepDone.
  ///
  /// In es, this message translates to:
  /// **'{step}: completado'**
  String orderStepDone(String step);

  /// No description provided for @orderStepCurrent.
  ///
  /// In es, this message translates to:
  /// **'{step}: estado actual'**
  String orderStepCurrent(String step);

  /// No description provided for @orderStepPending.
  ///
  /// In es, this message translates to:
  /// **'{step}: pendiente'**
  String orderStepPending(String step);

  /// No description provided for @cartBranch.
  ///
  /// In es, this message translates to:
  /// **'Pedido en {name}'**
  String cartBranch(String name);

  /// No description provided for @staffRoundLeaveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir sin enviar la ronda?'**
  String get staffRoundLeaveTitle;

  /// No description provided for @staffRoundLeaveMessage.
  ///
  /// In es, this message translates to:
  /// **'Se perderán los productos que agregaste.'**
  String get staffRoundLeaveMessage;

  /// No description provided for @staffRoundLeave.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get staffRoundLeave;

  /// No description provided for @staffRoundStay.
  ///
  /// In es, this message translates to:
  /// **'Seguir aquí'**
  String get staffRoundStay;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando'**
  String get loading;

  /// No description provided for @registerTermsLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando términos y condiciones…'**
  String get registerTermsLoading;

  /// No description provided for @registerAcceptTermsHint.
  ///
  /// In es, this message translates to:
  /// **'Acepta los términos y la política de datos para crear tu cuenta.'**
  String get registerAcceptTermsHint;

  /// No description provided for @cartAddClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get cartAddClosed;

  /// No description provided for @cartAddClosedHint.
  ///
  /// In es, this message translates to:
  /// **'La sucursal está cerrada; no recibe pedidos ahora.'**
  String get cartAddClosedHint;

  /// No description provided for @paymentCopyReference.
  ///
  /// In es, this message translates to:
  /// **'Copiar referencia'**
  String get paymentCopyReference;

  /// No description provided for @paymentReferenceCopied.
  ///
  /// In es, this message translates to:
  /// **'Referencia copiada'**
  String get paymentReferenceCopied;

  /// No description provided for @recoverResendIn.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código en {seconds} s'**
  String recoverResendIn(int seconds);

  /// No description provided for @staffDelayed.
  ///
  /// In es, this message translates to:
  /// **'Demorado'**
  String get staffDelayed;

  /// No description provided for @staffUrgent.
  ///
  /// In es, this message translates to:
  /// **'Urgente'**
  String get staffUrgent;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza SaborHub'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta versión de la app ya no está disponible. Instala la última versión desde la tienda para seguir pidiendo.'**
  String get updateRequiredMessage;

  /// No description provided for @updateAction.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get updateAction;

  /// No description provided for @updateOpenError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la tienda. Busca SaborHub en Google Play.'**
  String get updateOpenError;

  /// No description provided for @updateRecommendedMessage.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva de SaborHub con mejoras. Te recomendamos actualizar.'**
  String get updateRecommendedMessage;

  /// No description provided for @updateLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get updateLater;

  /// No description provided for @cartTotalNoteCashOnly.
  ///
  /// In es, this message translates to:
  /// **'El total final lo calcula el restaurante con los precios vigentes. Por ahora el pago se hace en la caja del restaurante.'**
  String get cartTotalNoteCashOnly;

  /// No description provided for @orderPayCashOnly.
  ///
  /// In es, this message translates to:
  /// **'El pago con tarjeta no está disponible por ahora. Paga en la caja del restaurante.'**
  String get orderPayCashOnly;

  /// No description provided for @crashReportsTitle.
  ///
  /// In es, this message translates to:
  /// **'Enviar reportes de fallos'**
  String get crashReportsTitle;

  /// No description provided for @crashReportsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Si la app falla, envía un reporte técnico sin tu nombre, correo ni identificación, para corregirlo.'**
  String get crashReportsSubtitle;

  /// No description provided for @pushChannelName.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get pushChannelName;

  /// No description provided for @pushChannelDescription.
  ///
  /// In es, this message translates to:
  /// **'Avisos del estado de tus pedidos y pagos.'**
  String get pushChannelDescription;

  /// No description provided for @pushSettingTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos de mis pedidos'**
  String get pushSettingTitle;

  /// No description provided for @pushSettingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Te avisamos cuando tu pedido o tu pago cambie de estado, aunque la app esté cerrada.'**
  String get pushSettingSubtitle;

  /// No description provided for @pushSettingBlocked.
  ///
  /// In es, this message translates to:
  /// **'Están bloqueados en los ajustes del teléfono. Toca para abrirlos.'**
  String get pushSettingBlocked;

  /// No description provided for @pushOrderUpdated.
  ///
  /// In es, this message translates to:
  /// **'Tu pedido cambió de estado.'**
  String get pushOrderUpdated;

  /// No description provided for @pushView.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get pushView;

  /// No description provided for @pushAskTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Te avisamos cuando esté listo?'**
  String get pushAskTitle;

  /// No description provided for @pushAskMessage.
  ///
  /// In es, this message translates to:
  /// **'Recibe un aviso cuando tu pedido se confirme, esté listo o cambie el estado de tu pago, aunque tengas la app cerrada. Puedes desactivarlo en Perfil.'**
  String get pushAskMessage;

  /// No description provided for @pushAskDecline.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get pushAskDecline;

  /// No description provided for @pushAskAccept.
  ///
  /// In es, this message translates to:
  /// **'Activar avisos'**
  String get pushAskAccept;

  /// No description provided for @loginOr.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get loginOr;

  /// No description provided for @socialContinueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get socialContinueWithGoogle;

  /// No description provided for @msgSocialSignInFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo entrar con Google. Inténtalo de nuevo.'**
  String get msgSocialSignInFailed;

  /// No description provided for @msgSocialSignInUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El ingreso con Google no está disponible en este teléfono. Entra con tu correo y contraseña.'**
  String get msgSocialSignInUnavailable;

  /// No description provided for @msgSocialSessionLost.
  ///
  /// In es, this message translates to:
  /// **'Se cerró la sesión de Google. Vuelve a entrar con Google para continuar.'**
  String get msgSocialSessionLost;

  /// No description provided for @socialCompleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Completa tu registro'**
  String get socialCompleteTitle;

  /// No description provided for @socialCompleteSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Entraste con Google como {email}. Para terminar, confirma tus datos y acepta los términos.'**
  String socialCompleteSubtitle(String email);

  /// No description provided for @socialCompleteNoEmail.
  ///
  /// In es, this message translates to:
  /// **'Entraste con Google. Para terminar, confirma tus datos y acepta los términos.'**
  String get socialCompleteNoEmail;

  /// No description provided for @socialLinkTitle.
  ///
  /// In es, this message translates to:
  /// **'Vincula tu cuenta'**
  String get socialLinkTitle;

  /// No description provided for @socialLinkBody.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes una cuenta en SaborHub con {email}. Escribe tu contraseña una sola vez para vincularla con Google; después podrás entrar de las dos formas.'**
  String socialLinkBody(String email);

  /// No description provided for @socialLinkSubmit.
  ///
  /// In es, this message translates to:
  /// **'Vincular y entrar'**
  String get socialLinkSubmit;

  /// No description provided for @linkedProvidersTitle.
  ///
  /// In es, this message translates to:
  /// **'Formas de entrar'**
  String get linkedProvidersTitle;

  /// No description provided for @linkedProviderGoogle.
  ///
  /// In es, this message translates to:
  /// **'Google'**
  String get linkedProviderGoogle;

  /// No description provided for @linkedProviderLinked.
  ///
  /// In es, this message translates to:
  /// **'Vinculado: puedes entrar con Google'**
  String get linkedProviderLinked;

  /// No description provided for @linkedProviderUnlink.
  ///
  /// In es, this message translates to:
  /// **'Desvincular'**
  String get linkedProviderUnlink;

  /// No description provided for @linkedProviderUnlinkTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Desvincular Google?'**
  String get linkedProviderUnlinkTitle;

  /// No description provided for @linkedProviderUnlinkMessage.
  ///
  /// In es, this message translates to:
  /// **'Ya no podrás entrar con Google. Seguirás entrando con tu correo y contraseña.'**
  String get linkedProviderUnlinkMessage;

  /// No description provided for @linkedProviderUnlinkNeedsPassword.
  ///
  /// In es, this message translates to:
  /// **'Para desvincular Google primero crea una contraseña con «¿Olvidaste tu contraseña?» en el inicio de sesión.'**
  String get linkedProviderUnlinkNeedsPassword;

  /// No description provided for @linkedProviderUnlinked.
  ///
  /// In es, this message translates to:
  /// **'Google desvinculado.'**
  String get linkedProviderUnlinked;

  /// No description provided for @requiredFieldsLegend.
  ///
  /// In es, this message translates to:
  /// **'* Campo obligatorio'**
  String get requiredFieldsLegend;

  /// No description provided for @fieldRequiredSemantics.
  ///
  /// In es, this message translates to:
  /// **'{label}, obligatorio'**
  String fieldRequiredSemantics(String label);

  /// No description provided for @passwordRequirementsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña debe tener:'**
  String get passwordRequirementsTitle;

  /// No description provided for @passwordReqLength.
  ///
  /// In es, this message translates to:
  /// **'Al menos 8 caracteres'**
  String get passwordReqLength;

  /// No description provided for @passwordReqUppercase.
  ///
  /// In es, this message translates to:
  /// **'Una letra mayúscula (A–Z)'**
  String get passwordReqUppercase;

  /// No description provided for @passwordReqNumber.
  ///
  /// In es, this message translates to:
  /// **'Un número'**
  String get passwordReqNumber;

  /// No description provided for @passwordReqSpecial.
  ///
  /// In es, this message translates to:
  /// **'Un carácter especial, por ejemplo # \$ ! _'**
  String get passwordReqSpecial;

  /// No description provided for @passwordReqMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas coinciden'**
  String get passwordReqMatch;

  /// No description provided for @passwordReqMet.
  ///
  /// In es, this message translates to:
  /// **'{requirement}: cumplido'**
  String passwordReqMet(String requirement);

  /// No description provided for @passwordReqPending.
  ///
  /// In es, this message translates to:
  /// **'{requirement}: pendiente'**
  String passwordReqPending(String requirement);

  /// No description provided for @passwordReqAllMet.
  ///
  /// In es, this message translates to:
  /// **'La contraseña cumple todos los requisitos.'**
  String get passwordReqAllMet;

  /// No description provided for @msgPasswordRequirementsUnmet.
  ///
  /// In es, this message translates to:
  /// **'La contraseña no cumple todos los requisitos de la lista.'**
  String get msgPasswordRequirementsUnmet;

  /// No description provided for @privacyDeleteBodyGoogle.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer. Tu cuenta no tiene contraseña: para confirmar, vuelve a entrar con Google.'**
  String get privacyDeleteBodyGoogle;

  /// No description provided for @privacyDeleteWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Confirmar con Google'**
  String get privacyDeleteWithGoogle;

  /// No description provided for @profileCreatePassword.
  ///
  /// In es, this message translates to:
  /// **'Crear contraseña'**
  String get profileCreatePassword;

  /// No description provided for @profileCreatePasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Para entrar también con tu correo, con un código enviado a tu correo'**
  String get profileCreatePasswordSubtitle;

  /// No description provided for @profilePasswordCreated.
  ///
  /// In es, this message translates to:
  /// **'Contraseña creada. Ya puedes entrar con tu correo y contraseña.'**
  String get profilePasswordCreated;

  /// No description provided for @locationOpenUntil.
  ///
  /// In es, this message translates to:
  /// **'Abierto · cierra a las {time}'**
  String locationOpenUntil(String time);

  /// No description provided for @locationClosedOpensToday.
  ///
  /// In es, this message translates to:
  /// **'Cerrado · abre hoy a las {time}'**
  String locationClosedOpensToday(String time);

  /// No description provided for @locationClosedOpensTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Cerrado · abre mañana a las {time}'**
  String locationClosedOpensTomorrow(String time);

  /// No description provided for @locationClosedOpensOnDay.
  ///
  /// In es, this message translates to:
  /// **'Cerrado · abre el {day} a las {time}'**
  String locationClosedOpensOnDay(String day, String time);

  /// No description provided for @weekdayMonday.
  ///
  /// In es, this message translates to:
  /// **'lunes'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In es, this message translates to:
  /// **'martes'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In es, this message translates to:
  /// **'miércoles'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In es, this message translates to:
  /// **'jueves'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In es, this message translates to:
  /// **'viernes'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In es, this message translates to:
  /// **'sábado'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In es, this message translates to:
  /// **'domingo'**
  String get weekdaySunday;

  /// No description provided for @locationEtaWalkMinutes.
  ///
  /// In es, this message translates to:
  /// **'≈ {minutes} min a pie'**
  String locationEtaWalkMinutes(int minutes);

  /// No description provided for @locationEtaDriveMinutes.
  ///
  /// In es, this message translates to:
  /// **'≈ {minutes} min en auto'**
  String locationEtaDriveMinutes(int minutes);

  /// No description provided for @locationEtaDriveHours.
  ///
  /// In es, this message translates to:
  /// **'≈ {hours} h en auto'**
  String locationEtaDriveHours(int hours);

  /// No description provided for @locationEtaDriveHoursMinutes.
  ///
  /// In es, this message translates to:
  /// **'≈ {hours} h {minutes} min en auto'**
  String locationEtaDriveHoursMinutes(int hours, int minutes);

  /// No description provided for @locationsSheetCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin locales} =1{1 local} other{{count} locales}}'**
  String locationsSheetCount(int count);

  /// No description provided for @locationsSheetHandleCollapsed.
  ///
  /// In es, this message translates to:
  /// **'Panel de locales contraído. Toca para ver más'**
  String get locationsSheetHandleCollapsed;

  /// No description provided for @locationsSheetHandleMedium.
  ///
  /// In es, this message translates to:
  /// **'Panel de locales a mitad de pantalla. Toca para expandir'**
  String get locationsSheetHandleMedium;

  /// No description provided for @locationsSheetHandleExpanded.
  ///
  /// In es, this message translates to:
  /// **'Panel de locales expandido. Toca para contraer'**
  String get locationsSheetHandleExpanded;

  /// No description provided for @locationCardClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar tarjeta del local'**
  String get locationCardClose;

  /// No description provided for @locationsFilterOpenNow.
  ///
  /// In es, this message translates to:
  /// **'Abiertos ahora'**
  String get locationsFilterOpenNow;

  /// No description provided for @locationsSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar restaurante, sucursal o dirección'**
  String get locationsSearchHint;

  /// No description provided for @locationsSearchClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get locationsSearchClear;

  /// No description provided for @locationsFilterEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get locationsFilterEmptyTitle;

  /// No description provided for @locationsFilterEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'No encontramos locales con esos filtros. Prueba ajustarlos o quitarlos.'**
  String get locationsFilterEmptyMessage;

  /// No description provided for @locationsClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get locationsClearFilters;

  /// No description provided for @locationsMyLocation.
  ///
  /// In es, this message translates to:
  /// **'Mi ubicación'**
  String get locationsMyLocation;

  /// No description provided for @locationsFitAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get locationsFitAll;

  /// No description provided for @locationsLocationUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Activa la ubicación o concede el permiso en los ajustes del teléfono para centrar el mapa en ti.'**
  String get locationsLocationUnavailable;

  /// No description provided for @cartItemRemoved.
  ///
  /// In es, this message translates to:
  /// **'Se quitó {name} del carrito'**
  String cartItemRemoved(String name);

  /// No description provided for @cartRemoveProduct.
  ///
  /// In es, this message translates to:
  /// **'Quitar {name} del carrito'**
  String cartRemoveProduct(String name);

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @menuOfflineNotice.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Estás viendo el menú guardado; reconéctate para pedir.'**
  String get menuOfflineNotice;

  /// No description provided for @cartAddOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get cartAddOffline;

  /// No description provided for @cartAddOfflineHint.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión; reconéctate para pedir con precios vigentes.'**
  String get cartAddOfflineHint;

  /// No description provided for @staffSuspendedTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu restaurante está suspendido. Los clientes no pueden hacer pedidos.'**
  String get staffSuspendedTitle;

  /// No description provided for @staffSuspendedReason.
  ///
  /// In es, this message translates to:
  /// **'Mensaje de la plataforma: {reason}'**
  String staffSuspendedReason(String reason);

  /// No description provided for @staffSuspendedSince.
  ///
  /// In es, this message translates to:
  /// **'Suspendido desde el {date}'**
  String staffSuspendedSince(String date);

  /// No description provided for @staffRoleSuperadmin.
  ///
  /// In es, this message translates to:
  /// **'Superadministrador'**
  String get staffRoleSuperadmin;

  /// No description provided for @staffRoleAdminRestaurante.
  ///
  /// In es, this message translates to:
  /// **'Administrador de restaurante'**
  String get staffRoleAdminRestaurante;

  /// No description provided for @staffScopePlatform.
  ///
  /// In es, this message translates to:
  /// **'Toda la plataforma'**
  String get staffScopePlatform;

  /// No description provided for @staffScopeRestaurant.
  ///
  /// In es, this message translates to:
  /// **'Todas las sucursales de tu restaurante'**
  String get staffScopeRestaurant;

  /// No description provided for @staffProfileHintManagement.
  ///
  /// In es, this message translates to:
  /// **'La gestión completa está en el panel web. Para cambiar tus datos o tu contraseña, usa también el panel web.'**
  String get staffProfileHintManagement;

  /// No description provided for @staffNavRestaurants.
  ///
  /// In es, this message translates to:
  /// **'Restaurantes'**
  String get staffNavRestaurants;

  /// No description provided for @staffMembershipExpiring.
  ///
  /// In es, this message translates to:
  /// **'La membresía de tu restaurante vence el {date}. Renuévala con la plataforma para evitar la suspensión.'**
  String staffMembershipExpiring(String date);

  /// No description provided for @staffMembershipExpired.
  ///
  /// In es, this message translates to:
  /// **'La membresía de tu restaurante venció el {date}. Renuévala con la plataforma para evitar la suspensión.'**
  String staffMembershipExpired(String date);

  /// No description provided for @platformTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurantes'**
  String get platformTitle;

  /// No description provided for @platformSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar restaurante'**
  String get platformSearchHint;

  /// No description provided for @platformSummaryOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencidas'**
  String get platformSummaryOverdue;

  /// No description provided for @platformSummaryDueSoon.
  ///
  /// In es, this message translates to:
  /// **'Por vencer'**
  String get platformSummaryDueSoon;

  /// No description provided for @platformSummarySuspended.
  ///
  /// In es, this message translates to:
  /// **'Suspendidos'**
  String get platformSummarySuspended;

  /// No description provided for @platformFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get platformFilterAll;

  /// No description provided for @platformFilterOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencidas'**
  String get platformFilterOverdue;

  /// No description provided for @platformFilterDueSoon.
  ///
  /// In es, this message translates to:
  /// **'Por vencer'**
  String get platformFilterDueSoon;

  /// No description provided for @platformFilterUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Al día'**
  String get platformFilterUpToDate;

  /// No description provided for @platformFilterNoDate.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get platformFilterNoDate;

  /// No description provided for @platformFilterSuspended.
  ///
  /// In es, this message translates to:
  /// **'Suspendidos'**
  String get platformFilterSuspended;

  /// No description provided for @platformMembershipUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Al día'**
  String get platformMembershipUpToDate;

  /// No description provided for @platformMembershipNoDate.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get platformMembershipNoDate;

  /// No description provided for @platformMembershipDueIn.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{Vence hoy} =1{Vence en 1 día} other{Vence en {days} días}}'**
  String platformMembershipDueIn(int days);

  /// No description provided for @platformMembershipOverdue.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{Venció hace 1 día} other{Venció hace {days} días}}'**
  String platformMembershipOverdue(int days);

  /// No description provided for @platformExpiresOn.
  ///
  /// In es, this message translates to:
  /// **'Vence el {date}'**
  String platformExpiresOn(String date);

  /// No description provided for @platformNoExpiry.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha de vencimiento'**
  String get platformNoExpiry;

  /// No description provided for @platformBranchesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin sucursales} =1{1 sucursal} other{{count} sucursales}}'**
  String platformBranchesCount(int count);

  /// No description provided for @platformStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get platformStatusActive;

  /// No description provided for @platformStatusSuspended.
  ///
  /// In es, this message translates to:
  /// **'Suspendido'**
  String get platformStatusSuspended;

  /// No description provided for @platformReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo: {reason}'**
  String platformReason(String reason);

  /// No description provided for @platformEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay restaurantes'**
  String get platformEmptyTitle;

  /// No description provided for @platformEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Cuando se creen restaurantes en la plataforma aparecerán aquí.'**
  String get platformEmptyMessage;

  /// No description provided for @platformNoResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get platformNoResultsTitle;

  /// No description provided for @platformNoResultsMessage.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otro filtro o con otra búsqueda.'**
  String get platformNoResultsMessage;

  /// No description provided for @platformClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get platformClearFilters;

  /// No description provided for @platformDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Restaurante'**
  String get platformDetailTitle;

  /// No description provided for @platformSectionData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get platformSectionData;

  /// No description provided for @platformFieldRuc.
  ///
  /// In es, this message translates to:
  /// **'RUC'**
  String get platformFieldRuc;

  /// No description provided for @platformFieldPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get platformFieldPhone;

  /// No description provided for @platformFieldEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get platformFieldEmail;

  /// No description provided for @platformSectionMembership.
  ///
  /// In es, this message translates to:
  /// **'Membresía'**
  String get platformSectionMembership;

  /// No description provided for @platformSectionBranches.
  ///
  /// In es, this message translates to:
  /// **'Sucursales'**
  String get platformSectionBranches;

  /// No description provided for @platformBranchActive.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get platformBranchActive;

  /// No description provided for @platformBranchInactive.
  ///
  /// In es, this message translates to:
  /// **'Inactiva'**
  String get platformBranchInactive;

  /// No description provided for @platformBranchesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Este restaurante no tiene sucursales.'**
  String get platformBranchesEmpty;

  /// No description provided for @platformBranchesError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las sucursales. Desliza hacia abajo para reintentar.'**
  String get platformBranchesError;

  /// No description provided for @platformActionRenew.
  ///
  /// In es, this message translates to:
  /// **'Renovar'**
  String get platformActionRenew;

  /// No description provided for @platformActionChangeExpiry.
  ///
  /// In es, this message translates to:
  /// **'Cambiar vencimiento'**
  String get platformActionChangeExpiry;

  /// No description provided for @platformActionSuspend.
  ///
  /// In es, this message translates to:
  /// **'Suspender'**
  String get platformActionSuspend;

  /// No description provided for @platformActionReactivate.
  ///
  /// In es, this message translates to:
  /// **'Reactivar'**
  String get platformActionReactivate;

  /// No description provided for @platformSaved.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados'**
  String get platformSaved;

  /// No description provided for @platformRenewTitle.
  ///
  /// In es, this message translates to:
  /// **'Renovar membresía'**
  String get platformRenewTitle;

  /// No description provided for @platformRenewMonths.
  ///
  /// In es, this message translates to:
  /// **'{months, plural, =1{1 mes} other{{months} meses}}'**
  String platformRenewMonths(int months);

  /// No description provided for @platformRenewResult.
  ///
  /// In es, this message translates to:
  /// **'Nuevo vencimiento: {date}'**
  String platformRenewResult(String date);

  /// No description provided for @platformRenewConfirm.
  ///
  /// In es, this message translates to:
  /// **'Renovar'**
  String get platformRenewConfirm;

  /// No description provided for @platformExpiryTitle.
  ///
  /// In es, this message translates to:
  /// **'Vencimiento de la membresía'**
  String get platformExpiryTitle;

  /// No description provided for @platformExpiryRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar fecha'**
  String get platformExpiryRemove;

  /// No description provided for @platformSuspendTitle.
  ///
  /// In es, this message translates to:
  /// **'Suspender restaurante'**
  String get platformSuspendTitle;

  /// No description provided for @platformSuspendMessage.
  ///
  /// In es, this message translates to:
  /// **'Los clientes no podrán hacer pedidos en sus sucursales hasta que lo reactives.'**
  String get platformSuspendMessage;

  /// No description provided for @platformSuspendReasonLabel.
  ///
  /// In es, this message translates to:
  /// **'Motivo (opcional)'**
  String get platformSuspendReasonLabel;

  /// No description provided for @platformReasonExpired.
  ///
  /// In es, this message translates to:
  /// **'Membresía vencida'**
  String get platformReasonExpired;

  /// No description provided for @platformReasonUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Pago mensual pendiente'**
  String get platformReasonUnpaid;

  /// No description provided for @platformReasonBreach.
  ///
  /// In es, this message translates to:
  /// **'Incumplimiento de contrato'**
  String get platformReasonBreach;

  /// No description provided for @platformSuspendConfirm.
  ///
  /// In es, this message translates to:
  /// **'Suspender'**
  String get platformSuspendConfirm;

  /// No description provided for @platformReactivateTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Reactivar {name}?'**
  String platformReactivateTitle(String name);

  /// No description provided for @platformReactivateMessage.
  ///
  /// In es, this message translates to:
  /// **'Volverá a recibir pedidos de clientes.'**
  String get platformReactivateMessage;

  /// No description provided for @platformReactivateConfirm.
  ///
  /// In es, this message translates to:
  /// **'Reactivar'**
  String get platformReactivateConfirm;

  /// No description provided for @platformSuspendedByMembership.
  ///
  /// In es, this message translates to:
  /// **'Suspendido automáticamente: membresía vencida'**
  String get platformSuspendedByMembership;

  /// No description provided for @platformRenewedReactivated.
  ///
  /// In es, this message translates to:
  /// **'Membresía renovada y restaurante reactivado'**
  String get platformRenewedReactivated;

  /// No description provided for @platformRenewedStillSuspended.
  ///
  /// In es, this message translates to:
  /// **'Membresía renovada. Sigue suspendido por: {reason}'**
  String platformRenewedStillSuspended(String reason);

  /// No description provided for @platformRenewedStillSuspendedNoReason.
  ///
  /// In es, this message translates to:
  /// **'Membresía renovada. Sigue suspendido.'**
  String get platformRenewedStillSuspendedNoReason;

  /// No description provided for @platformRenewWillReactivate.
  ///
  /// In es, this message translates to:
  /// **'Al renovar se reactivará automáticamente.'**
  String get platformRenewWillReactivate;

  /// No description provided for @platformRenewNoReactivate.
  ///
  /// In es, this message translates to:
  /// **'Está suspendido por otro motivo: renovar no lo reactiva.'**
  String get platformRenewNoReactivate;

  /// No description provided for @msgEnterRestaurantName.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el nombre del restaurante.'**
  String get msgEnterRestaurantName;

  /// No description provided for @msgEnterBranchName.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el nombre de la sucursal.'**
  String get msgEnterBranchName;

  /// No description provided for @msgEnterAddress.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la dirección.'**
  String get msgEnterAddress;

  /// No description provided for @msgInvalidRuc.
  ///
  /// In es, this message translates to:
  /// **'El RUC debe tener 13 dígitos.'**
  String get msgInvalidRuc;

  /// No description provided for @msgFieldTooLong.
  ///
  /// In es, this message translates to:
  /// **'El texto es demasiado largo.'**
  String get msgFieldTooLong;

  /// No description provided for @msgInvalidLatitude.
  ///
  /// In es, this message translates to:
  /// **'La latitud debe ser un número entre -90 y 90.'**
  String get msgInvalidLatitude;

  /// No description provided for @msgInvalidLongitude.
  ///
  /// In es, this message translates to:
  /// **'La longitud debe ser un número entre -180 y 180.'**
  String get msgInvalidLongitude;

  /// No description provided for @msgCoordinatesTogether.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la latitud y la longitud, o deja ambas vacías.'**
  String get msgCoordinatesTogether;

  /// No description provided for @platformNewRestaurant.
  ///
  /// In es, this message translates to:
  /// **'Nuevo restaurante'**
  String get platformNewRestaurant;

  /// No description provided for @platformFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar restaurante'**
  String get platformFormEditTitle;

  /// No description provided for @platformFormName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get platformFormName;

  /// No description provided for @platformFormRuc.
  ///
  /// In es, this message translates to:
  /// **'RUC (opcional)'**
  String get platformFormRuc;

  /// No description provided for @platformFormRucHelper.
  ///
  /// In es, this message translates to:
  /// **'13 dígitos'**
  String get platformFormRucHelper;

  /// No description provided for @platformFormPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (opcional)'**
  String get platformFormPhone;

  /// No description provided for @platformFormEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo (opcional)'**
  String get platformFormEmail;

  /// No description provided for @platformFormCreateRestaurant.
  ///
  /// In es, this message translates to:
  /// **'Crear restaurante'**
  String get platformFormCreateRestaurant;

  /// No description provided for @platformFormSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get platformFormSave;

  /// No description provided for @platformFormCreated.
  ///
  /// In es, this message translates to:
  /// **'Creado correctamente'**
  String get platformFormCreated;

  /// No description provided for @platformDiscardTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar los cambios?'**
  String get platformDiscardTitle;

  /// No description provided for @platformDiscardMessage.
  ///
  /// In es, this message translates to:
  /// **'Si sales ahora perderás lo que escribiste.'**
  String get platformDiscardMessage;

  /// No description provided for @platformDiscardKeep.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get platformDiscardKeep;

  /// No description provided for @platformDiscardConfirm.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get platformDiscardConfirm;

  /// No description provided for @platformActionEditData.
  ///
  /// In es, this message translates to:
  /// **'Editar datos'**
  String get platformActionEditData;

  /// No description provided for @platformActionAddBranch.
  ///
  /// In es, this message translates to:
  /// **'Agregar sucursal'**
  String get platformActionAddBranch;

  /// No description provided for @platformActionCreateAdmin.
  ///
  /// In es, this message translates to:
  /// **'Crear administrador'**
  String get platformActionCreateAdmin;

  /// No description provided for @platformBranchFormTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva sucursal'**
  String get platformBranchFormTitle;

  /// No description provided for @platformBranchFormName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la sucursal'**
  String get platformBranchFormName;

  /// No description provided for @platformBranchFormAddress.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get platformBranchFormAddress;

  /// No description provided for @platformBranchFormPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (opcional)'**
  String get platformBranchFormPhone;

  /// No description provided for @platformBranchFormCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear sucursal'**
  String get platformBranchFormCreate;

  /// No description provided for @platformLocationTitle.
  ///
  /// In es, this message translates to:
  /// **'Ubicación en el mapa'**
  String get platformLocationTitle;

  /// No description provided for @platformLocationHint.
  ///
  /// In es, this message translates to:
  /// **'Toca el mapa para colocar el marcador o escribe las coordenadas. Es opcional: sin ubicación la sucursal no aparece en el mapa de la app.'**
  String get platformLocationHint;

  /// No description provided for @platformLocationLatitude.
  ///
  /// In es, this message translates to:
  /// **'Latitud'**
  String get platformLocationLatitude;

  /// No description provided for @platformLocationLongitude.
  ///
  /// In es, this message translates to:
  /// **'Longitud'**
  String get platformLocationLongitude;

  /// No description provided for @platformLocationUseMine.
  ///
  /// In es, this message translates to:
  /// **'Usar mi ubicación'**
  String get platformLocationUseMine;

  /// No description provided for @platformLocationLocating.
  ///
  /// In es, this message translates to:
  /// **'Buscando tu ubicación…'**
  String get platformLocationLocating;

  /// No description provided for @platformLocationUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No pudimos obtener tu ubicación. Revisa el permiso y el GPS.'**
  String get platformLocationUnavailable;

  /// No description provided for @platformLocationMapSemantics.
  ///
  /// In es, this message translates to:
  /// **'Mapa para elegir la ubicación. Toca un punto para mover el marcador.'**
  String get platformLocationMapSemantics;

  /// No description provided for @platformLocationMarkerSemantics.
  ///
  /// In es, this message translates to:
  /// **'Marcador de la sucursal'**
  String get platformLocationMarkerSemantics;

  /// No description provided for @platformAdminFormTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo administrador'**
  String get platformAdminFormTitle;

  /// No description provided for @platformAdminFormCargo.
  ///
  /// In es, this message translates to:
  /// **'Cargo: administrador del restaurante'**
  String get platformAdminFormCargo;

  /// No description provided for @platformAdminFormIdentification.
  ///
  /// In es, this message translates to:
  /// **'Identificación'**
  String get platformAdminFormIdentification;

  /// No description provided for @platformAdminFormNames.
  ///
  /// In es, this message translates to:
  /// **'Nombres'**
  String get platformAdminFormNames;

  /// No description provided for @platformAdminFormSurnames.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get platformAdminFormSurnames;

  /// No description provided for @platformAdminFormEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get platformAdminFormEmail;

  /// No description provided for @platformAdminFormPhone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (opcional)'**
  String get platformAdminFormPhone;

  /// No description provided for @platformAdminFormPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña inicial'**
  String get platformAdminFormPassword;

  /// No description provided for @platformAdminFormCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear administrador'**
  String get platformAdminFormCreate;

  /// No description provided for @platformSectionAdmins.
  ///
  /// In es, this message translates to:
  /// **'Administradores'**
  String get platformSectionAdmins;

  /// No description provided for @platformAdminsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Este restaurante aún no tiene administrador.'**
  String get platformAdminsEmpty;

  /// No description provided for @platformAdminsError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los administradores. Desliza hacia abajo para reintentar.'**
  String get platformAdminsError;

  /// No description provided for @msgEnterAdminIdentification.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la identificación.'**
  String get msgEnterAdminIdentification;

  /// No description provided for @msgEnterAdminNames.
  ///
  /// In es, this message translates to:
  /// **'Ingresa los nombres.'**
  String get msgEnterAdminNames;

  /// No description provided for @msgEnterAdminSurnames.
  ///
  /// In es, this message translates to:
  /// **'Ingresa los apellidos.'**
  String get msgEnterAdminSurnames;

  /// No description provided for @msgEnterAdminEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el correo electrónico.'**
  String get msgEnterAdminEmail;

  /// No description provided for @branchRatingLabel.
  ///
  /// In es, this message translates to:
  /// **'{rating} ★ ({count})'**
  String branchRatingLabel(String rating, int count);

  /// No description provided for @branchRatingSemantics.
  ///
  /// In es, this message translates to:
  /// **'{rating} de 5 estrellas, {count, plural, one{{count} calificación} other{{count} calificaciones}}'**
  String branchRatingSemantics(String rating, int count);

  /// No description provided for @cuisineMariscos.
  ///
  /// In es, this message translates to:
  /// **'Mariscos'**
  String get cuisineMariscos;

  /// No description provided for @cuisineComidaTipica.
  ///
  /// In es, this message translates to:
  /// **'Comida típica'**
  String get cuisineComidaTipica;

  /// No description provided for @cuisineParrilla.
  ///
  /// In es, this message translates to:
  /// **'Parrilla'**
  String get cuisineParrilla;

  /// No description provided for @cuisinePollo.
  ///
  /// In es, this message translates to:
  /// **'Pollo'**
  String get cuisinePollo;

  /// No description provided for @cuisinePizza.
  ///
  /// In es, this message translates to:
  /// **'Pizza'**
  String get cuisinePizza;

  /// No description provided for @cuisineHamburguesas.
  ///
  /// In es, this message translates to:
  /// **'Hamburguesas'**
  String get cuisineHamburguesas;

  /// No description provided for @cuisineComidaRapida.
  ///
  /// In es, this message translates to:
  /// **'Comida rápida'**
  String get cuisineComidaRapida;

  /// No description provided for @cuisineCafeteria.
  ///
  /// In es, this message translates to:
  /// **'Cafetería'**
  String get cuisineCafeteria;

  /// No description provided for @cuisinePostres.
  ///
  /// In es, this message translates to:
  /// **'Postres'**
  String get cuisinePostres;

  /// No description provided for @cuisineVegetariana.
  ///
  /// In es, this message translates to:
  /// **'Vegetariana'**
  String get cuisineVegetariana;

  /// No description provided for @cuisineInternacional.
  ///
  /// In es, this message translates to:
  /// **'Internacional'**
  String get cuisineInternacional;

  /// No description provided for @cuisineBebidas.
  ///
  /// In es, this message translates to:
  /// **'Bebidas'**
  String get cuisineBebidas;

  /// No description provided for @recommendationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Recomendados para «{query}»'**
  String recommendationsTitle(String query);

  /// No description provided for @orderRateTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo estuvo tu pedido?'**
  String get orderRateTitle;

  /// No description provided for @orderRateSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar calificación'**
  String get orderRateSubmit;

  /// No description provided for @orderRateThanks.
  ///
  /// In es, this message translates to:
  /// **'¡Gracias por tu calificación!'**
  String get orderRateThanks;

  /// No description provided for @orderRated.
  ///
  /// In es, this message translates to:
  /// **'Calificaste con {count, plural, one{1 estrella} other{{count} estrellas}}'**
  String orderRated(int count);

  /// No description provided for @ratingStars.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 estrella} other{{count} estrellas}}'**
  String ratingStars(int count);

  /// No description provided for @msgPickupTooSoon.
  ///
  /// In es, this message translates to:
  /// **'Elige una hora con al menos 15 minutos de anticipación.'**
  String get msgPickupTooSoon;

  /// No description provided for @msgPickupTooFar.
  ///
  /// In es, this message translates to:
  /// **'Solo puedes programar el retiro dentro de las próximas 24 horas.'**
  String get msgPickupTooFar;

  /// No description provided for @msgPickupOutsideHours.
  ///
  /// In es, this message translates to:
  /// **'El local está cerrado a esa hora. Elige una hora dentro de su horario.'**
  String get msgPickupOutsideHours;

  /// No description provided for @msgPickupClosedNow.
  ///
  /// In es, this message translates to:
  /// **'El local está cerrado ahora. Programa una hora de retiro.'**
  String get msgPickupClosedNow;

  /// No description provided for @msgReorderNothing.
  ///
  /// In es, this message translates to:
  /// **'Ningún producto de ese pedido está disponible ahora.'**
  String get msgReorderNothing;

  /// No description provided for @cartPickupTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo lo retiras?'**
  String get cartPickupTitle;

  /// No description provided for @cartPickupAsap.
  ///
  /// In es, this message translates to:
  /// **'Lo antes posible'**
  String get cartPickupAsap;

  /// No description provided for @cartPickupSchedule.
  ///
  /// In es, this message translates to:
  /// **'Programar'**
  String get cartPickupSchedule;

  /// No description provided for @cartPickupAsapReady.
  ///
  /// In es, this message translates to:
  /// **'Listo en unos {minutes} min'**
  String cartPickupAsapReady(int minutes);

  /// No description provided for @cartPickupAsapPlain.
  ///
  /// In es, this message translates to:
  /// **'Lo preparan apenas llegue tu pedido.'**
  String get cartPickupAsapPlain;

  /// No description provided for @cartPickupClosedNow.
  ///
  /// In es, this message translates to:
  /// **'Este local está cerrado ahora. Programa una hora de retiro.'**
  String get cartPickupClosedNow;

  /// No description provided for @cartPickupChosen.
  ///
  /// In es, this message translates to:
  /// **'Retiro: {when}'**
  String cartPickupChosen(String when);

  /// No description provided for @cartPickupChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar hora'**
  String get cartPickupChange;

  /// No description provided for @cartPickupToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get cartPickupToday;

  /// No description provided for @cartPickupTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get cartPickupTomorrow;

  /// No description provided for @cartPickupWhen.
  ///
  /// In es, this message translates to:
  /// **'{day} a las {time}'**
  String cartPickupWhen(String day, String time);

  /// No description provided for @cartPickupPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Hora de retiro'**
  String get cartPickupPickerTitle;

  /// No description provided for @cartPickupPickTime.
  ///
  /// In es, this message translates to:
  /// **'Elegir hora: {time}'**
  String cartPickupPickTime(String time);

  /// No description provided for @cartPickupConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get cartPickupConfirm;

  /// No description provided for @cartPickupHint.
  ///
  /// In es, this message translates to:
  /// **'Entre 15 minutos y 24 horas desde ahora.'**
  String get cartPickupHint;

  /// No description provided for @cartNoteAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar nota'**
  String get cartNoteAdd;

  /// No description provided for @cartNoteEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar nota'**
  String get cartNoteEdit;

  /// No description provided for @cartNoteTitle.
  ///
  /// In es, this message translates to:
  /// **'Nota para la cocina'**
  String get cartNoteTitle;

  /// No description provided for @cartNoteHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: sin cebolla'**
  String get cartNoteHint;

  /// No description provided for @cartNoteSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get cartNoteSave;

  /// No description provided for @cartNoteRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar nota'**
  String get cartNoteRemove;

  /// No description provided for @noteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota: {note}'**
  String noteLabel(String note);

  /// No description provided for @orderReorder.
  ///
  /// In es, this message translates to:
  /// **'Pedir de nuevo'**
  String get orderReorder;

  /// No description provided for @orderReorderBusy.
  ///
  /// In es, this message translates to:
  /// **'Preparando tu carrito…'**
  String get orderReorderBusy;

  /// No description provided for @reorderAdded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{Agregamos 1 producto} other{Agregamos {count} productos}}'**
  String reorderAdded(int count);

  /// No description provided for @reorderUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No disponibles: {names}'**
  String reorderUnavailable(String names);

  /// No description provided for @reorderPriceChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambió el precio de {names}'**
  String reorderPriceChanged(String names);

  /// No description provided for @reorderAdjusted.
  ///
  /// In es, this message translates to:
  /// **'Ajustamos la cantidad de {names}'**
  String reorderAdjusted(String names);

  /// No description provided for @reorderDismiss.
  ///
  /// In es, this message translates to:
  /// **'Cerrar resumen'**
  String get reorderDismiss;

  /// No description provided for @orderPickupAt.
  ///
  /// In es, this message translates to:
  /// **'Retiro programado: {when}'**
  String orderPickupAt(String when);

  /// No description provided for @orderReadyEstimate.
  ///
  /// In es, this message translates to:
  /// **'Listo aprox. a las {time}'**
  String orderReadyEstimate(String time);

  /// No description provided for @staffPickupAt.
  ///
  /// In es, this message translates to:
  /// **'Retira a las {time}'**
  String staffPickupAt(String time);

  /// No description provided for @staffPickupAtDay.
  ///
  /// In es, this message translates to:
  /// **'Retira {day} a las {time}'**
  String staffPickupAtDay(String day, String time);

  /// No description provided for @staffNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota: {note}'**
  String staffNoteLabel(String note);

  /// No description provided for @branchEstimateLabel.
  ///
  /// In es, this message translates to:
  /// **'~{minutes} min'**
  String branchEstimateLabel(int minutes);

  /// No description provided for @branchEstimateSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tiempo estimado {minutes, plural, one{1 minuto} other{{minutes} minutos}}'**
  String branchEstimateSemantics(int minutes);

  /// No description provided for @menuSearchLabel.
  ///
  /// In es, this message translates to:
  /// **'Buscar en el menú'**
  String get menuSearchLabel;

  /// No description provided for @menuSearchClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get menuSearchClear;

  /// No description provided for @menuSearchEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No encontramos «{query}»'**
  String menuSearchEmptyTitle(String query);

  /// No description provided for @menuSearchEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otro nombre o ingrediente.'**
  String get menuSearchEmptyMessage;

  /// No description provided for @menuSearchOtherCategoriesMessage.
  ///
  /// In es, this message translates to:
  /// **'Hay coincidencias en otras categorías del menú.'**
  String get menuSearchOtherCategoriesMessage;

  /// No description provided for @menuSearchAllCategories.
  ///
  /// In es, this message translates to:
  /// **'Ver en todas las categorías'**
  String get menuSearchAllCategories;

  /// No description provided for @favoritesChip.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get favoritesChip;

  /// No description provided for @favoriteAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar a favoritos'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get favoriteRemove;

  /// No description provided for @favoriteAdded.
  ///
  /// In es, this message translates to:
  /// **'Guardado en favoritos'**
  String get favoriteAdded;

  /// No description provided for @favoriteRemoved.
  ///
  /// In es, this message translates to:
  /// **'Quitado de favoritos'**
  String get favoriteRemoved;

  /// No description provided for @menuFavoritesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos aquí'**
  String get menuFavoritesEmptyTitle;

  /// No description provided for @menuFavoritesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Toca el corazón de un producto para guardarlo aquí'**
  String get menuFavoritesEmptyMessage;

  /// No description provided for @locationsFavoritesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes locales favoritos'**
  String get locationsFavoritesEmptyTitle;

  /// No description provided for @locationsFavoritesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Toca el corazón de un local para guardarlo aquí.'**
  String get locationsFavoritesEmptyMessage;

  /// No description provided for @orderPickupCodeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu código de retiro'**
  String get orderPickupCodeTitle;

  /// No description provided for @orderPickupCodeHint.
  ///
  /// In es, this message translates to:
  /// **'Dilo en caja al retirar'**
  String get orderPickupCodeHint;

  /// No description provided for @orderPickupCodeSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tu código de retiro: {digits}. Dilo en caja al retirar.'**
  String orderPickupCodeSemantics(String digits);

  /// No description provided for @orderPickupCodeShort.
  ///
  /// In es, this message translates to:
  /// **'Código de retiro: {code}'**
  String orderPickupCodeShort(String code);

  /// No description provided for @staffPickupCodeTitle.
  ///
  /// In es, this message translates to:
  /// **'Código de retiro'**
  String get staffPickupCodeTitle;

  /// No description provided for @staffPickupCodeMessage.
  ///
  /// In es, this message translates to:
  /// **'Pide al cliente el código de 4 dígitos del pedido n.º {id}.'**
  String staffPickupCodeMessage(int id);

  /// No description provided for @staffPickupCodeLabel.
  ///
  /// In es, this message translates to:
  /// **'Código de 4 dígitos'**
  String get staffPickupCodeLabel;

  /// No description provided for @staffPickupCodeConfirm.
  ///
  /// In es, this message translates to:
  /// **'Entregar'**
  String get staffPickupCodeConfirm;

  /// No description provided for @staffPickupCodeFormat.
  ///
  /// In es, this message translates to:
  /// **'Escribe los 4 dígitos.'**
  String get staffPickupCodeFormat;

  /// No description provided for @staffPickupCodeCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get staffPickupCodeCancel;

  /// No description provided for @msgPickupCodeRequired.
  ///
  /// In es, this message translates to:
  /// **'Pide al cliente su código de retiro.'**
  String get msgPickupCodeRequired;

  /// No description provided for @staffNavProducts.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get staffNavProducts;

  /// No description provided for @staffProductsTitle.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get staffProductsTitle;

  /// No description provided for @staffProductsSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar producto'**
  String get staffProductsSearch;

  /// No description provided for @staffProductsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Esta sucursal no tiene productos.'**
  String get staffProductsEmpty;

  /// No description provided for @staffProductsNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Ningún producto coincide con «{query}».'**
  String staffProductsNoMatch(String query);

  /// No description provided for @staffProductsHint.
  ///
  /// In es, this message translates to:
  /// **'Apaga un producto cuando se acabe: los clientes dejan de verlo en el menú.'**
  String get staffProductsHint;

  /// No description provided for @staffProductAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get staffProductAvailable;

  /// No description provided for @staffProductUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get staffProductUnavailable;

  /// No description provided for @staffPauseAction.
  ///
  /// In es, this message translates to:
  /// **'Pausar pedidos'**
  String get staffPauseAction;

  /// No description provided for @staffPauseSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Pausar pedidos'**
  String get staffPauseSheetTitle;

  /// No description provided for @staffPauseSheetMessage.
  ///
  /// In es, this message translates to:
  /// **'Los clientes no podrán pedir en línea durante este tiempo.'**
  String get staffPauseSheetMessage;

  /// No description provided for @staffPauseMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String staffPauseMinutes(int minutes);

  /// No description provided for @staffPauseReasonLabel.
  ///
  /// In es, this message translates to:
  /// **'Motivo (opcional)'**
  String get staffPauseReasonLabel;

  /// No description provided for @staffPauseConfirm.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get staffPauseConfirm;

  /// No description provided for @staffPausedBanner.
  ///
  /// In es, this message translates to:
  /// **'Pedidos pausados hasta {time}'**
  String staffPausedBanner(String time);

  /// No description provided for @staffPauseResume.
  ///
  /// In es, this message translates to:
  /// **'Reanudar'**
  String get staffPauseResume;

  /// No description provided for @staffPauseResumed.
  ///
  /// In es, this message translates to:
  /// **'Pedidos reanudados.'**
  String get staffPauseResumed;

  /// No description provided for @branchPausedUntil.
  ///
  /// In es, this message translates to:
  /// **'No recibe pedidos hasta las {time}'**
  String branchPausedUntil(String time);

  /// No description provided for @cartPickupPausedNow.
  ///
  /// In es, this message translates to:
  /// **'Este local no recibe pedidos hasta las {time}. Programa tu retiro después de la pausa.'**
  String cartPickupPausedNow(String time);

  /// No description provided for @msgPickupBranchPaused.
  ///
  /// In es, this message translates to:
  /// **'El local pausó los pedidos por ahora. Programa una hora de retiro después de la pausa.'**
  String get msgPickupBranchPaused;

  /// No description provided for @msgPickupBeforePauseEnds.
  ///
  /// In es, this message translates to:
  /// **'Elige una hora posterior al fin de la pausa.'**
  String get msgPickupBeforePauseEnds;

  /// No description provided for @staffNewOrderSoundTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonido de pedidos nuevos'**
  String get staffNewOrderSoundTitle;

  /// No description provided for @staffNewOrderSoundSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Suena y vibra cuando llega un pedido nuevo a tu cola.'**
  String get staffNewOrderSoundSubtitle;

  /// No description provided for @newOrderChannelName.
  ///
  /// In es, this message translates to:
  /// **'Pedidos nuevos'**
  String get newOrderChannelName;

  /// No description provided for @newOrderChannelDescription.
  ///
  /// In es, this message translates to:
  /// **'Aviso con sonido cuando llega un pedido nuevo al local.'**
  String get newOrderChannelDescription;

  /// No description provided for @newOrderNotificationTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Pedido nuevo} other{{count} pedidos nuevos}}'**
  String newOrderNotificationTitle(int count);

  /// No description provided for @newOrderNotificationBody.
  ///
  /// In es, this message translates to:
  /// **'Revisa la cola de pedidos.'**
  String get newOrderNotificationBody;

  /// No description provided for @staffPickupCodeSkip.
  ///
  /// In es, this message translates to:
  /// **'Entregar sin código'**
  String get staffPickupCodeSkip;

  /// No description provided for @staffPickupCodeSkipConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirma que verificaste el pedido con el cliente'**
  String get staffPickupCodeSkipConfirm;

  /// No description provided for @staffPickupCodeBlocked.
  ///
  /// In es, this message translates to:
  /// **'Pide a un administrador que entregue este pedido'**
  String get staffPickupCodeBlocked;

  /// No description provided for @staffPickupCodeSkipAccept.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get staffPickupCodeSkipAccept;

  /// No description provided for @staffDelayNoticeTag.
  ///
  /// In es, this message translates to:
  /// **'Sin confirmar'**
  String get staffDelayNoticeTag;

  /// No description provided for @staffDelayNoticeSemantics.
  ///
  /// In es, this message translates to:
  /// **'Pedido demorado: aún sin confirmar'**
  String get staffDelayNoticeSemantics;

  /// No description provided for @staffDelayAlertsTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos de pedidos demorados'**
  String get staffDelayAlertsTitle;

  /// No description provided for @staffDelayAlertsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Te avisamos cuando un pedido lleve varios minutos sin confirmar, aunque la app esté cerrada.'**
  String get staffDelayAlertsSubtitle;

  /// No description provided for @staffDelayAskTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Te avisamos de pedidos demorados?'**
  String get staffDelayAskTitle;

  /// No description provided for @staffDelayAskMessage.
  ///
  /// In es, this message translates to:
  /// **'Recibe un aviso cuando un pedido de tu sucursal lleve varios minutos sin confirmar, aunque tengas la app cerrada. Puedes desactivarlo en Perfil.'**
  String get staffDelayAskMessage;

  /// No description provided for @staffDelayPushFallback.
  ///
  /// In es, this message translates to:
  /// **'Hay un pedido demorado sin confirmar.'**
  String get staffDelayPushFallback;

  /// No description provided for @msgEnterAddressAlias.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un nombre para la dirección, por ejemplo Casa.'**
  String get msgEnterAddressAlias;

  /// No description provided for @msgEnterAddressStreet.
  ///
  /// In es, this message translates to:
  /// **'Ingresa la calle o dirección.'**
  String get msgEnterAddressStreet;

  /// No description provided for @msgAddressAliasTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre no puede superar 40 caracteres.'**
  String get msgAddressAliasTooLong;

  /// No description provided for @msgAddressStreetTooLong.
  ///
  /// In es, this message translates to:
  /// **'La calle no puede superar 200 caracteres.'**
  String get msgAddressStreetTooLong;

  /// No description provided for @msgAddressReferenceTooLong.
  ///
  /// In es, this message translates to:
  /// **'La referencia no puede superar 200 caracteres.'**
  String get msgAddressReferenceTooLong;

  /// No description provided for @msgAddressLocationRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige un punto en el mapa.'**
  String get msgAddressLocationRequired;

  /// No description provided for @msgDeliveryAddressRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige una dirección de entrega.'**
  String get msgDeliveryAddressRequired;

  /// No description provided for @msgDeliveryQuoteRequired.
  ///
  /// In es, this message translates to:
  /// **'Espera la cotización del envío antes de pedir.'**
  String get msgDeliveryQuoteRequired;

  /// No description provided for @msgDeliveryUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El envío a domicilio no está disponible para este pedido.'**
  String get msgDeliveryUnavailable;

  /// No description provided for @msgDeliveryBranchClosed.
  ///
  /// In es, this message translates to:
  /// **'Este local está cerrado ahora.'**
  String get msgDeliveryBranchClosed;

  /// No description provided for @msgDeliveryBranchPaused.
  ///
  /// In es, this message translates to:
  /// **'El local pausó los pedidos por ahora. Intenta cuando reanude.'**
  String get msgDeliveryBranchPaused;

  /// No description provided for @profileAddresses.
  ///
  /// In es, this message translates to:
  /// **'Mis direcciones'**
  String get profileAddresses;

  /// No description provided for @profileAddressesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Direcciones guardadas para envíos a domicilio'**
  String get profileAddressesSubtitle;

  /// No description provided for @addressesTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis direcciones'**
  String get addressesTitle;

  /// No description provided for @addressesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes direcciones'**
  String get addressesEmptyTitle;

  /// No description provided for @addressesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Guarda tu dirección para pedir a domicilio.'**
  String get addressesEmptyMessage;

  /// No description provided for @addressesAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar dirección'**
  String get addressesAdd;

  /// No description provided for @addressesLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Alcanzaste el máximo de {max} direcciones. Elimina una para agregar otra.'**
  String addressesLimitReached(int max);

  /// No description provided for @addressesEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar dirección'**
  String get addressesEdit;

  /// No description provided for @addressesDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar dirección'**
  String get addressesDelete;

  /// No description provided for @addressesDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta dirección?'**
  String get addressesDeleteConfirmTitle;

  /// No description provided for @addressesDeleteConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará «{alias}». Tus pedidos anteriores conservarán su dirección.'**
  String addressesDeleteConfirmMessage(String alias);

  /// No description provided for @addressesDeleted.
  ///
  /// In es, this message translates to:
  /// **'Dirección eliminada'**
  String get addressesDeleted;

  /// No description provided for @addressesSaved.
  ///
  /// In es, this message translates to:
  /// **'Dirección guardada'**
  String get addressesSaved;

  /// No description provided for @addressFormNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva dirección'**
  String get addressFormNewTitle;

  /// No description provided for @addressFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar dirección'**
  String get addressFormEditTitle;

  /// No description provided for @addressFormAlias.
  ///
  /// In es, this message translates to:
  /// **'Nombre (ej. Casa, Trabajo)'**
  String get addressFormAlias;

  /// No description provided for @addressFormStreet.
  ///
  /// In es, this message translates to:
  /// **'Calle y número'**
  String get addressFormStreet;

  /// No description provided for @addressFormReference.
  ///
  /// In es, this message translates to:
  /// **'Referencia (opcional)'**
  String get addressFormReference;

  /// No description provided for @addressFormReferenceHint.
  ///
  /// In es, this message translates to:
  /// **'Edificio, piso, color de casa...'**
  String get addressFormReferenceHint;

  /// No description provided for @addressFormMapTitle.
  ///
  /// In es, this message translates to:
  /// **'Ubicación en el mapa'**
  String get addressFormMapTitle;

  /// No description provided for @addressFormMapHint.
  ///
  /// In es, this message translates to:
  /// **'Mueve el mapa para ubicar el pin en tu punto de entrega.'**
  String get addressFormMapHint;

  /// No description provided for @addressFormMapSemantics.
  ///
  /// In es, this message translates to:
  /// **'Mapa para elegir tu punto de entrega'**
  String get addressFormMapSemantics;

  /// No description provided for @addressFormPrivacyNotice.
  ///
  /// In es, this message translates to:
  /// **'Tu ubicación solo se envía si guardas esta dirección.'**
  String get addressFormPrivacyNotice;

  /// No description provided for @addressFormSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar dirección'**
  String get addressFormSave;

  /// No description provided for @addressFormSaveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get addressFormSaveChanges;

  /// No description provided for @branchDeliveryCost.
  ///
  /// In es, this message translates to:
  /// **'Envío a domicilio: {cost}'**
  String branchDeliveryCost(String cost);

  /// No description provided for @cartModeDelivery.
  ///
  /// In es, this message translates to:
  /// **'A domicilio'**
  String get cartModeDelivery;

  /// No description provided for @cartDeliveryAddressTitle.
  ///
  /// In es, this message translates to:
  /// **'Dirección de entrega'**
  String get cartDeliveryAddressTitle;

  /// No description provided for @cartDeliveryAddressEmpty.
  ///
  /// In es, this message translates to:
  /// **'Agrega una dirección para recibir tu pedido.'**
  String get cartDeliveryAddressEmpty;

  /// No description provided for @cartDeliveryAddressSelect.
  ///
  /// In es, this message translates to:
  /// **'Elegir dirección'**
  String get cartDeliveryAddressSelect;

  /// No description provided for @cartDeliveryAddressChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get cartDeliveryAddressChange;

  /// No description provided for @cartDeliveryAddressSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una dirección'**
  String get cartDeliveryAddressSheetTitle;

  /// No description provided for @cartDeliveryQuoting.
  ///
  /// In es, this message translates to:
  /// **'Calculando envío...'**
  String get cartDeliveryQuoting;

  /// No description provided for @cartDeliveryNoService.
  ///
  /// In es, this message translates to:
  /// **'Esta sucursal no tiene envío a domicilio disponible por ahora.'**
  String get cartDeliveryNoService;

  /// No description provided for @cartDeliveryOutOfRange.
  ///
  /// In es, this message translates to:
  /// **'Fuera de cobertura (a {distance} km de la sucursal).'**
  String cartDeliveryOutOfRange(String distance);

  /// No description provided for @cartDeliveryOutOfRangePlain.
  ///
  /// In es, this message translates to:
  /// **'Tu dirección está fuera de la zona de cobertura.'**
  String get cartDeliveryOutOfRangePlain;

  /// No description provided for @cartDeliveryBelowMinimum.
  ///
  /// In es, this message translates to:
  /// **'Te faltan {missing} para el mínimo de {minimum}.'**
  String cartDeliveryBelowMinimum(String missing, String minimum);

  /// No description provided for @cartDeliveryUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El envío no está disponible para esta dirección.'**
  String get cartDeliveryUnavailable;

  /// No description provided for @cartSubtotal.
  ///
  /// In es, this message translates to:
  /// **'Subtotal'**
  String get cartSubtotal;

  /// No description provided for @cartDeliveryFee.
  ///
  /// In es, this message translates to:
  /// **'Envío'**
  String get cartDeliveryFee;

  /// No description provided for @cartDeliveryPaymentNote.
  ///
  /// In es, this message translates to:
  /// **'Paga con tarjeta antes de que salga tu pedido, o en efectivo al recibirlo.'**
  String get cartDeliveryPaymentNote;

  /// No description provided for @cartDeliveryPaymentNoteCashOnly.
  ///
  /// In es, this message translates to:
  /// **'Paga en efectivo al recibir tu pedido.'**
  String get cartDeliveryPaymentNoteCashOnly;

  /// No description provided for @cartDeliveryPausedNow.
  ///
  /// In es, this message translates to:
  /// **'Este local no recibe pedidos hasta las {time}.'**
  String cartDeliveryPausedNow(String time);

  /// No description provided for @cartDeliveryClosedNow.
  ///
  /// In es, this message translates to:
  /// **'Este local está cerrado ahora.'**
  String get cartDeliveryClosedNow;

  /// No description provided for @orderStatusEnCamino.
  ///
  /// In es, this message translates to:
  /// **'En camino'**
  String get orderStatusEnCamino;

  /// No description provided for @orderStatusListoDelivery.
  ///
  /// In es, this message translates to:
  /// **'Listo para envío'**
  String get orderStatusListoDelivery;

  /// No description provided for @orderStatusUnknown.
  ///
  /// In es, this message translates to:
  /// **'En proceso'**
  String get orderStatusUnknown;

  /// No description provided for @orderModalityUnknown.
  ///
  /// In es, this message translates to:
  /// **'Pedido'**
  String get orderModalityUnknown;

  /// No description provided for @orderDeliveryAddressTitle.
  ///
  /// In es, this message translates to:
  /// **'Dirección de entrega'**
  String get orderDeliveryAddressTitle;

  /// No description provided for @orderArrivalEstimate.
  ///
  /// In es, this message translates to:
  /// **'Llegada aprox. a las {time}'**
  String orderArrivalEstimate(String time);

  /// No description provided for @orderDeliveryCodeHint.
  ///
  /// In es, this message translates to:
  /// **'Dale este código al repartidor cuando recibas tu pedido'**
  String get orderDeliveryCodeHint;

  /// No description provided for @orderDeliveryCodeSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tu código de retiro: {digits}. Dale este código al repartidor cuando recibas tu pedido.'**
  String orderDeliveryCodeSemantics(String digits);

  /// No description provided for @orderPayCardDeliveryHint.
  ///
  /// In es, this message translates to:
  /// **'Puedes pagar con tarjeta antes de que salga tu pedido, o en efectivo al recibirlo.'**
  String get orderPayCardDeliveryHint;

  /// No description provided for @orderPayCashDeliveryOnly.
  ///
  /// In es, this message translates to:
  /// **'El pago con tarjeta no está disponible por ahora. Paga en efectivo al recibir tu pedido.'**
  String get orderPayCashDeliveryOnly;

  /// No description provided for @staffNavDeliveries.
  ///
  /// In es, this message translates to:
  /// **'Entregas'**
  String get staffNavDeliveries;

  /// No description provided for @staffRoleRepartidor.
  ///
  /// In es, this message translates to:
  /// **'Repartidor'**
  String get staffRoleRepartidor;

  /// No description provided for @staffDelivery.
  ///
  /// In es, this message translates to:
  /// **'Domicilio'**
  String get staffDelivery;

  /// No description provided for @staffWaitingDriver.
  ///
  /// In es, this message translates to:
  /// **'Esperando repartidor'**
  String get staffWaitingDriver;

  /// No description provided for @staffDriverAssigned.
  ///
  /// In es, this message translates to:
  /// **'Repartidor: {name}'**
  String staffDriverAssigned(String name);

  /// No description provided for @staffDriverAssignedGeneric.
  ///
  /// In es, this message translates to:
  /// **'Repartidor asignado'**
  String get staffDriverAssignedGeneric;

  /// No description provided for @deliveriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Entregas'**
  String get deliveriesTitle;

  /// No description provided for @deliveriesMineSection.
  ///
  /// In es, this message translates to:
  /// **'Mis entregas'**
  String get deliveriesMineSection;

  /// No description provided for @deliveriesAvailableSection.
  ///
  /// In es, this message translates to:
  /// **'Disponibles'**
  String get deliveriesAvailableSection;

  /// No description provided for @deliveriesMineEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes entregas asignadas.'**
  String get deliveriesMineEmpty;

  /// No description provided for @deliveriesAvailableEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay entregas disponibles por ahora.'**
  String get deliveriesAvailableEmpty;

  /// No description provided for @deliveriesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin entregas por ahora'**
  String get deliveriesEmptyTitle;

  /// No description provided for @deliveriesEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás los pedidos a domicilio listos para repartir.'**
  String get deliveriesEmptyMessage;

  /// No description provided for @deliveriesOfflineBanner.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Mostrando la última lista disponible.'**
  String get deliveriesOfflineBanner;

  /// No description provided for @deliveryDistanceKm.
  ///
  /// In es, this message translates to:
  /// **'{km} km'**
  String deliveryDistanceKm(String km);

  /// No description provided for @deliveryDistanceMeters.
  ///
  /// In es, this message translates to:
  /// **'{meters} m'**
  String deliveryDistanceMeters(int meters);

  /// No description provided for @deliveryReadyNow.
  ///
  /// In es, this message translates to:
  /// **'Listo hace un momento'**
  String get deliveryReadyNow;

  /// No description provided for @deliveryReadyMinutes.
  ///
  /// In es, this message translates to:
  /// **'Listo hace {minutes} min'**
  String deliveryReadyMinutes(int minutes);

  /// No description provided for @deliveryReadyHours.
  ///
  /// In es, this message translates to:
  /// **'Listo hace {hours} h {minutes} min'**
  String deliveryReadyHours(int hours, int minutes);

  /// No description provided for @deliveryPaidBadge.
  ///
  /// In es, this message translates to:
  /// **'Ya pagado'**
  String get deliveryPaidBadge;

  /// No description provided for @deliveryCollectCash.
  ///
  /// In es, this message translates to:
  /// **'Cobrar en efectivo: {amount}'**
  String deliveryCollectCash(String amount);

  /// No description provided for @deliveryAddressHiddenHint.
  ///
  /// In es, this message translates to:
  /// **'Verás la dirección al tomarlo'**
  String get deliveryAddressHiddenHint;

  /// No description provided for @deliveryActionTake.
  ///
  /// In es, this message translates to:
  /// **'Tomar'**
  String get deliveryActionTake;

  /// No description provided for @deliveryActionDirections.
  ///
  /// In es, this message translates to:
  /// **'Cómo llegar'**
  String get deliveryActionDirections;

  /// No description provided for @deliveryActionCall.
  ///
  /// In es, this message translates to:
  /// **'Llamar'**
  String get deliveryActionCall;

  /// No description provided for @deliveryActionStartRoute.
  ///
  /// In es, this message translates to:
  /// **'Salir a entregar'**
  String get deliveryActionStartRoute;

  /// No description provided for @deliveryActionComplete.
  ///
  /// In es, this message translates to:
  /// **'Entregar'**
  String get deliveryActionComplete;

  /// No description provided for @deliveryStartConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir a entregar el pedido #{id}?'**
  String deliveryStartConfirmTitle(int id);

  /// No description provided for @deliveryStartConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Avisaremos al cliente que su pedido va en camino.'**
  String get deliveryStartConfirmMessage;

  /// No description provided for @deliveryStartConfirmAccept.
  ///
  /// In es, this message translates to:
  /// **'Salir a entregar'**
  String get deliveryStartConfirmAccept;

  /// No description provided for @deliveryCashCheckbox.
  ///
  /// In es, this message translates to:
  /// **'Recibí {amount} en efectivo'**
  String deliveryCashCheckbox(String amount);

  /// No description provided for @deliveryCodeBlocked.
  ///
  /// In es, this message translates to:
  /// **'Pide a un administrador que cierre esta entrega'**
  String get deliveryCodeBlocked;

  /// No description provided for @deliveryAlreadyPaidNotice.
  ///
  /// In es, this message translates to:
  /// **'Este pedido ya está pagado. Confirma de nuevo sin cobrar.'**
  String get deliveryAlreadyPaidNotice;

  /// No description provided for @deliveryCashRequiredNotice.
  ///
  /// In es, this message translates to:
  /// **'Este pedido requiere cobro en efectivo. Marca la casilla y confirma.'**
  String get deliveryCashRequiredNotice;

  /// No description provided for @deliveryDirectionsError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el mapa.'**
  String get deliveryDirectionsError;

  /// No description provided for @deliveryCallError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el marcador telefónico.'**
  String get deliveryCallError;

  /// No description provided for @deliveryCompleted.
  ///
  /// In es, this message translates to:
  /// **'Entrega registrada'**
  String get deliveryCompleted;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
