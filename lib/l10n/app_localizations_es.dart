// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'SaborHub';

  @override
  String get pageNotFound => 'Página no encontrada';

  @override
  String get navLocations => 'Locales';

  @override
  String get navMenu => 'Menú';

  @override
  String get navCart => 'Carrito';

  @override
  String get navOrders => 'Mis pedidos';

  @override
  String get navOrdersTab => 'Pedidos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get retry => 'Reintentar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get loadError => 'No se pudo cargar';

  @override
  String get viewMenu => 'Ver menú';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get logoutConfirm => '¿Quieres cerrar tu sesión en este dispositivo?';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get email => 'Correo electrónico';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get loginWelcome => '¡Bienvenido de nuevo!';

  @override
  String get loginSubtitle => 'Inicia sesión con tu cuenta de SaborHub.';

  @override
  String get loginSessionExpired =>
      'Tu sesión expiró por seguridad. Vuelve a iniciar sesión.';

  @override
  String get loginIdentifier => 'Correo electrónico o identificación';

  @override
  String get loginIdentifierHint => 'Ej.: ana@correo.com o 1312345678';

  @override
  String get loginForgot => '¿Olvidaste tu contraseña?';

  @override
  String get loginNoAccount => '¿No tienes cuenta?';

  @override
  String get registerSubtitle => 'Regístrate para pedir desde la app.';

  @override
  String get registerIdentification => 'Identificación (cédula o pasaporte)';

  @override
  String get registerNames => 'Nombres';

  @override
  String get registerSurnames => 'Apellidos';

  @override
  String get registerPhone => 'Teléfono (opcional)';

  @override
  String get registerHaveAccount => '¿Ya tienes cuenta?';

  @override
  String get registerSignIn => 'Inicia sesión';

  @override
  String get registerTermsLoadError =>
      'No se pudieron cargar los términos y condiciones.';

  @override
  String get registerAccept =>
      'Leí y acepto los términos y condiciones y la política de protección de datos personales.';

  @override
  String get registerViewTerms => 'Ver términos';

  @override
  String get registerViewPrivacy => 'Ver política de datos';

  @override
  String get recoverTitle => 'Recuperar contraseña';

  @override
  String get recoverIntro =>
      'Escribe el correo de tu cuenta y te enviaremos un código para crear una contraseña nueva.';

  @override
  String get recoverSendCode => 'Enviar código';

  @override
  String recoverCodeSentTo(String email) {
    return 'Código enviado a $email';
  }

  @override
  String get recoverChangeEmail => 'Cambiar correo';

  @override
  String get recoverCodeLabel => 'Código de 6 dígitos';

  @override
  String get recoverNewPassword => 'Contraseña nueva';

  @override
  String get recoverChangePassword => 'Cambiar contraseña';

  @override
  String get recoverResend => 'Reenviar código';

  @override
  String get recoverDoneTitle => 'Tu contraseña se cambió';

  @override
  String get recoverDoneMessage =>
      'Ya puedes iniciar sesión con tu contraseña nueva.';

  @override
  String get recoverCodeSent =>
      'Si el correo está registrado, te enviamos un código de 6 dígitos. Vence en 15 minutos.';

  @override
  String get menuEmptyTitle => 'El menú está vacío';

  @override
  String get menuEmptyMessage =>
      'Vuelve más tarde para ver los productos del día.';

  @override
  String get menuAll => 'Todos';

  @override
  String productLeft(int count) {
    return 'Quedan $count';
  }

  @override
  String get productAvailable => 'Disponible';

  @override
  String get productSoldOut => 'Agotado';

  @override
  String get cartEmptyTitle => 'Tu carrito está vacío';

  @override
  String get cartEmptyMessage =>
      'Agrega productos desde el menú para hacer tu pedido.';

  @override
  String get ordersEmptyTitle => 'Aún no tienes pedidos';

  @override
  String get ordersEmptyMessage =>
      'Cuando hagas un pedido podrás seguir aquí su estado.';

  @override
  String get profileYourAccount => 'Tu cuenta';

  @override
  String get profilePrivacy => 'Privacidad y datos';

  @override
  String get profilePrivacySubtitle =>
      'Descargar mis datos o eliminar la cuenta';

  @override
  String get profileLegalInfo => 'Información legal';

  @override
  String get legalTerms => 'Términos y condiciones';

  @override
  String get legalPrivacy => 'Política de protección de datos';

  @override
  String get legalPrivacyShort => 'Protección de datos';

  @override
  String legalVersion(String version) {
    return 'Versión del $version';
  }

  @override
  String get legalSpanishOnly => '';

  @override
  String get privacyDataHeader => 'Datos que guardamos de ti';

  @override
  String get privacyName => 'Nombre';

  @override
  String get privacyIdentification => 'Identificación';

  @override
  String get privacyEmail => 'Correo';

  @override
  String get privacyPhone => 'Teléfono';

  @override
  String get privacyClientType => 'Tipo de cliente';

  @override
  String get privacyCreated => 'Cuenta creada';

  @override
  String get privacyOrders => 'Pedidos registrados';

  @override
  String get privacyTerms => 'Términos aceptados';

  @override
  String get privacyNotRegistered => 'No registrado';

  @override
  String get privacyNoRecord => 'Sin registro';

  @override
  String privacyTermsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String privacyTermsVersionOn(String version, String date) {
    return 'Versión $version, el $date';
  }

  @override
  String get privacyContact =>
      'Para corregir algún dato o ejercer otro de tus derechos, escríbenos (ver la política de protección de datos).';

  @override
  String get privacyDownload => 'Descargar mis datos';

  @override
  String get privacyShareSubject => 'Mis datos de SaborHub';

  @override
  String get privacyViewPolicy => 'Ver política de protección de datos';

  @override
  String get privacyDeleteHeader => 'Eliminar cuenta';

  @override
  String get privacyDeleteExplain =>
      'Se borran tu identificación, nombres, correo, teléfono y contraseña, y no podrás volver a entrar con esta cuenta. Tus pedidos se conservan sin datos que te identifiquen. No se puede deshacer.';

  @override
  String get privacyDeleteButton => 'Eliminar mi cuenta';

  @override
  String get privacyDeleteTitle => '¿Eliminar tu cuenta?';

  @override
  String get privacyDeleteBody =>
      'Esta acción no se puede deshacer. Escribe tu contraseña para confirmar.';

  @override
  String get privacyDeleted =>
      'Tu cuenta y tus datos personales se eliminaron.';

  @override
  String get msgEnterIdentification => 'Ingresa tu identificación.';

  @override
  String get msgEnterNames => 'Ingresa tus nombres.';

  @override
  String get msgEnterSurnames => 'Ingresa tus apellidos.';

  @override
  String get msgEnterEmail => 'Ingresa tu correo electrónico.';

  @override
  String get msgInvalidEmail => 'Ingresa un correo electrónico válido.';

  @override
  String get msgInvalidPhone => 'Ingresa un teléfono válido.';

  @override
  String get msgEnterPassword => 'Ingresa una contraseña.';

  @override
  String get msgPasswordPolicy =>
      'La contraseña debe tener al menos 8 caracteres, una mayúscula, un número y un carácter especial.';

  @override
  String get msgPasswordsDontMatch => 'Las contraseñas no coinciden.';

  @override
  String get msgOtpSixDigits => 'El código tiene 6 dígitos.';

  @override
  String get msgEnterLoginCredentials =>
      'Ingresa tu correo o identificación y tu contraseña.';

  @override
  String get msgEnterLoginIdentifier => 'Ingresa tu correo o identificación.';

  @override
  String get msgEnterLoginPassword => 'Ingresa tu contraseña.';

  @override
  String get msgMustAcceptTerms =>
      'Debes aceptar los términos y condiciones y la política de protección de datos.';

  @override
  String get msgConfirmWithPassword => 'Ingresa tu contraseña para confirmar.';

  @override
  String get msgStaffNotAllowed =>
      'Esta app es para clientes. El personal del restaurante debe usar el módulo de administración.';

  @override
  String get msgAccountCreatedLoginManually =>
      'Tu cuenta se creó. Inicia sesión con tu correo y contraseña.';

  @override
  String get msgBiometricCancelled => 'Se canceló la verificación.';

  @override
  String get msgBiometricFailed =>
      'No pudimos verificar tu huella o rostro. Inténtalo de nuevo o usa tu contraseña.';

  @override
  String get msgBiometricUnavailable =>
      'Tu teléfono no tiene huella ni rostro configurados para desbloquear.';

  @override
  String get msgBiometricRevoked =>
      'El ingreso con huella o rostro ya no es válido. Inicia sesión con tu contraseña para volver a activarlo.';

  @override
  String get loginBiometric => 'Ingresar con huella o rostro';

  @override
  String get biometricLoginReason =>
      'Verifica tu identidad para ingresar a SaborHub';

  @override
  String get biometricEnableReason =>
      'Verifica tu identidad para activar el ingreso con huella o rostro';

  @override
  String get profileBiometricEnabled => 'Ingreso con huella o rostro activado.';

  @override
  String get biometricOfferTitle => '¿Activar el inicio con huella o rostro?';

  @override
  String get biometricOfferMessage =>
      'La próxima vez entrarás sin escribir tu contraseña. Tu huella o rostro no salen del teléfono.';

  @override
  String get biometricOfferAccept => 'Activar';

  @override
  String get biometricOfferDecline => 'Ahora no';

  @override
  String get profileBiometricReset => 'Restablecer huella o rostro';

  @override
  String get profileBiometricResetSubtitle =>
      'Quita el ingreso con huella de este teléfono, por ejemplo para usarlo con otra cuenta.';

  @override
  String get profileBiometricResetTitle => '¿Restablecer huella o rostro?';

  @override
  String get profileBiometricResetMessage =>
      'Se quitará el ingreso con huella o rostro de este teléfono. La próxima cuenta que ingrese con contraseña podrá activarlo.';

  @override
  String get profileBiometricResetConfirm => 'Restablecer';

  @override
  String get profileBiometricResetDone =>
      'Listo. Al ingresar con contraseña te ofreceremos activarlo de nuevo.';

  @override
  String get msgNetwork =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get msgSessionExpired => 'Tu sesión expiró. Inicia sesión nuevamente.';

  @override
  String get msgUnexpected =>
      'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get msgUnexpectedResponse => 'Respuesta inesperada del servidor.';

  @override
  String get cartAdd => 'Agregar';

  @override
  String get cartIncrease => 'Agregar una unidad';

  @override
  String get cartDecrease => 'Quitar una unidad';

  @override
  String get cartRemove => 'Quitar del carrito';

  @override
  String get cartModeTitle => 'Modalidad';

  @override
  String get cartModeOnline => 'Para retirar';

  @override
  String get cartModeInPerson => 'Consumir aquí';

  @override
  String get cartTotal => 'Total';

  @override
  String get cartTotalNote =>
      'El total final lo calcula el restaurante con los precios vigentes. Puedes pagar con tarjeta desde el detalle del pedido o en la caja del restaurante.';

  @override
  String get cartPlaceOrder => 'Hacer pedido';

  @override
  String cartOrderPlaced(int id) {
    return 'Pedido #$id enviado.';
  }

  @override
  String cartMaxReached(int max) {
    return 'Máximo $max unidades';
  }

  @override
  String get cartClear => 'Vaciar carrito';

  @override
  String get cartClearConfirm => '¿Quitar todos los productos del carrito?';

  @override
  String get msgCartEmpty => 'Tu carrito está vacío.';

  @override
  String orderNumber(int id) {
    return 'Pedido #$id';
  }

  @override
  String orderItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
    );
    return '$_temp0';
  }

  @override
  String get orderStatusSolicitado => 'Solicitado';

  @override
  String get orderStatusConfirmado => 'Confirmado';

  @override
  String get orderStatusEnPreparacion => 'En preparación';

  @override
  String get orderStatusListo => 'Listo para retirar';

  @override
  String get orderStatusEntregado => 'Entregado';

  @override
  String get orderStatusCancelado => 'Cancelado';

  @override
  String get orderInProgress => 'En curso';

  @override
  String get orderHistory => 'Anteriores';

  @override
  String get orderProducts => 'Productos';

  @override
  String get orderPayment => 'Pago';

  @override
  String get orderNoPayment => 'Aún no hay un pago registrado.';

  @override
  String orderPayCard(String amount) {
    return 'Pagar $amount con tarjeta';
  }

  @override
  String get orderPayCardHint =>
      'Pagas en la página segura de Payphone: la app no ve los datos de tu tarjeta.';

  @override
  String get orderPayOpenError => 'No se pudo abrir la página de pago.';

  @override
  String get paymentPendiente => 'Pendiente';

  @override
  String get paymentAprobado => 'Aprobado';

  @override
  String get paymentRechazado => 'Rechazado';

  @override
  String get paymentReembolsado => 'Reembolsado';

  @override
  String get paymentEfectivo => 'Efectivo';

  @override
  String get paymentTarjeta => 'Tarjeta';

  @override
  String get paymentTransferencia => 'Transferencia';

  @override
  String get paymentResultTitle => 'Resultado del pago';

  @override
  String get paymentResultChecking => 'Verificando el pago…';

  @override
  String get paymentResultApproved => '¡Pago aprobado!';

  @override
  String get paymentResultPending => 'Pago pendiente';

  @override
  String get paymentResultRejected => 'Pago rechazado';

  @override
  String get paymentResultRefunded => 'Pago reembolsado';

  @override
  String get paymentResultNone => 'No se registró el pago';

  @override
  String get paymentResultNoneMessage =>
      'Si cancelaste o cerraste la página de Payphone antes de terminar, no se hizo ningún cobro. Puedes intentarlo de nuevo desde el pedido.';

  @override
  String get paymentResultViewOrder => 'Ver pedido';

  @override
  String get paymentAmount => 'Monto';

  @override
  String get paymentReference => 'Referencia';

  @override
  String get paymentNoReference => 'Sin referencia';

  @override
  String get paymentStatus => 'Estado';

  @override
  String get paymentMethod => 'Método';

  @override
  String get paymentDate => 'Fecha';

  @override
  String get paymentOrder => 'Pedido';

  @override
  String get orderCancelledInfo =>
      'El restaurante canceló este pedido. Si ya estaba pagado, el pago se marca como reembolsado.';

  @override
  String get orderChangesHint =>
      'Para cambiar o cancelar el pedido, acércate a la caja del restaurante.';

  @override
  String get orderLiveHint => 'Se actualiza automáticamente.';

  @override
  String get orderNotFound => 'No encontramos este pedido.';

  @override
  String get profileEditData => 'Editar mis datos';

  @override
  String get profileEditSubtitle => 'Nombres, apellidos y teléfono';

  @override
  String get profileChangePassword => 'Cambiar contraseña';

  @override
  String get profileChangePasswordSubtitle =>
      'Con un código enviado a tu correo';

  @override
  String get profileChangePhoto => 'Cambiar foto de perfil';

  @override
  String get profilePhotoTake => 'Tomar foto';

  @override
  String get profilePhotoChoose => 'Elegir de la galería';

  @override
  String get profilePhotoRemove => 'Quitar foto';

  @override
  String get profilePhotoUpdated => 'Foto de perfil actualizada';

  @override
  String get profilePhotoRemoved => 'Foto de perfil eliminada';

  @override
  String get profilePhotoHint =>
      'Solo tú ves tu foto en la app. Puedes quitarla cuando quieras.';

  @override
  String get profileSave => 'Guardar cambios';

  @override
  String get profileSaved => 'Datos guardados';

  @override
  String get profileFixedFields =>
      'La identificación y el correo identifican tu cuenta y no se pueden cambiar.';

  @override
  String profilePasswordIntro(String email) {
    return 'Te enviaremos un código de 6 dígitos a $email para confirmar que eres tú.';
  }

  @override
  String get profilePasswordChanged => 'Contraseña actualizada';

  @override
  String get profileLoadError => 'No se pudo cargar tu perfil';

  @override
  String get paymentsTitle => 'Mis pagos';

  @override
  String get profilePaymentsSubtitle => 'Historial de pagos de tus pedidos';

  @override
  String get paymentsMonthTotal => 'Pagado este mes';

  @override
  String get paymentsEmptyTitle => 'Aún no tienes pagos';

  @override
  String get paymentsEmptyMessage => 'Cuando pagues un pedido, aparecerá aquí.';

  @override
  String get branchesTitle => 'Elige dónde pedir';

  @override
  String get branchOpen => 'Abierta';

  @override
  String get branchClosed => 'Cerrada';

  @override
  String get branchSelected => 'Elegida';

  @override
  String get branchesEmptyTitle => 'Aún no hay restaurantes disponibles';

  @override
  String get branchesEmptyMessage => 'Vuelve a intentarlo más tarde.';

  @override
  String get branchChange => 'Cambiar de sucursal';

  @override
  String get branchClosedNotice =>
      'Esta sucursal está cerrada ahora. Puedes ver el menú, pero no recibirá pedidos hasta que abra.';

  @override
  String get branchSwitchTitle => '¿Cambiar de sucursal?';

  @override
  String get branchSwitchMessage =>
      'Tu carrito tiene productos de otra sucursal. Si cambias, se vaciará.';

  @override
  String get branchSwitchConfirm => 'Cambiar y vaciar';

  @override
  String branchDistanceKm(String km) {
    return 'a $km km';
  }

  @override
  String branchDistanceMeters(int meters) {
    return 'a $meters m';
  }

  @override
  String get locationsTitle => 'Locales';

  @override
  String get locationOpen => 'Abierto';

  @override
  String get locationClosed => 'Cerrado';

  @override
  String get locationNearest => 'Más cercano';

  @override
  String get locationChoose => 'Elegir';

  @override
  String get locationDirections => 'Cómo llegar';

  @override
  String get locationReviews => 'Ver reseñas en Google';

  @override
  String get orderReviewTitle => '¿Cómo te fue?';

  @override
  String get orderReviewBody => 'Deja tu reseña en Google';

  @override
  String get orderReviewAction => 'Escribir reseña';

  @override
  String get reviewOpenError => 'No se pudo abrir Google.';

  @override
  String locationsMapSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mapa con $count locales',
      one: 'Mapa con 1 local',
      zero: 'Mapa sin locales con ubicación',
    );
    return '$_temp0';
  }

  @override
  String get locationsMapOffline => 'Mapa sin conexión';

  @override
  String get locationsOpenMapError =>
      'No se pudo abrir la aplicación de mapas.';

  @override
  String get msgOrderChangeNotAllowed =>
      'No puedes hacer este cambio en el pedido.';

  @override
  String get msgPaymentReferenceRequired =>
      'Escribe el número de referencia del pago.';

  @override
  String get staffNavOrders => 'Pedidos';

  @override
  String get staffNavKitchen => 'Cocina';

  @override
  String get staffNavReady => 'Listos';

  @override
  String get staffNavTables => 'Mesas';

  @override
  String get staffBoardTitle => 'Pedidos en curso';

  @override
  String get staffBoardEmpty => 'No hay pedidos en curso';

  @override
  String get staffKitchenTitle => 'Cocina';

  @override
  String get staffKitchenEmpty => 'No hay pedidos por preparar';

  @override
  String get staffReadyTitle => 'Listos para servir';

  @override
  String get staffReadyEmpty => 'No hay pedidos listos para servir';

  @override
  String get staffTablesTitle => 'Mesas';

  @override
  String get staffTablesEmpty => 'No hay mesas activas';

  @override
  String get staffTablesEmptyHint => 'Las mesas se crean desde el panel web.';

  @override
  String get staffTableFree => 'Libre';

  @override
  String get staffTableBusy => 'Ocupada';

  @override
  String staffTableOpenOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pedidos abiertos',
      one: '1 pedido abierto',
    );
    return '$_temp0';
  }

  @override
  String staffTablePending(String amount) {
    return 'Por cobrar: $amount';
  }

  @override
  String get staffTableEmpty => 'Esta mesa no tiene pedidos abiertos';

  @override
  String staffTableFallbackName(int id) {
    return 'Mesa $id';
  }

  @override
  String get staffNewRound => 'Nueva ronda';

  @override
  String staffTakeOrderTitle(String table) {
    return 'Nueva ronda · $table';
  }

  @override
  String get staffMenuEmpty => 'No hay productos disponibles en esta sucursal';

  @override
  String get staffSendToKitchen => 'Enviar a cocina';

  @override
  String staffRoundSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos',
      one: '1 producto',
      zero: 'Sin productos',
    );
    return '$_temp0 · $total';
  }

  @override
  String get staffRoundSent => 'Ronda enviada a cocina';

  @override
  String staffAddOne(String product) {
    return 'Agregar $product';
  }

  @override
  String staffRemoveOne(String product) {
    return 'Quitar $product';
  }

  @override
  String staffQuantityOf(int count, String product) {
    return '$count de $product';
  }

  @override
  String staffOrderNumber(int id) {
    return 'Pedido #$id';
  }

  @override
  String get staffOnline => 'En línea';

  @override
  String get staffCounter => 'En caja';

  @override
  String get staffFinalConsumer => 'Consumidor final';

  @override
  String get staffElapsedNow => 'Ahora';

  @override
  String staffElapsedMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String staffElapsedHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get staffStatusReady => 'Listo';

  @override
  String get staffPaid => 'Cobrado';

  @override
  String get staffUnpaid => 'Por cobrar';

  @override
  String get staffActionConfirm => 'Confirmar';

  @override
  String get staffActionStartPreparing => 'Iniciar preparación';

  @override
  String get staffActionReady => 'Marcar listo';

  @override
  String get staffActionDeliver => 'Entregar';

  @override
  String get staffActionCharge => 'Cobrar';

  @override
  String get staffActionCancel => 'Cancelar pedido';

  @override
  String staffCancelTitle(int id) {
    return '¿Cancelar el pedido #$id?';
  }

  @override
  String get staffCancelMessage =>
      'Se devuelve el stock y, si tenía un pago, se anula. No se puede deshacer.';

  @override
  String get staffCancelKeep => 'Volver';

  @override
  String get staffCancelConfirm => 'Sí, cancelar';

  @override
  String staffChargeTitle(int id) {
    return 'Cobrar pedido #$id';
  }

  @override
  String get staffChargeMethod => 'Método de pago';

  @override
  String get staffChargeReference => 'Número de referencia';

  @override
  String get staffChargeReferenceOptional => 'Número de referencia (opcional)';

  @override
  String staffChargeConfirm(String amount) {
    return 'Registrar cobro de $amount';
  }

  @override
  String get staffCharged => 'Cobro registrado';

  @override
  String get staffRoleAdmin => 'Administrador de sucursal';

  @override
  String get staffRoleCajero => 'Cajero';

  @override
  String get staffRoleEmpleado => 'Empleado';

  @override
  String get staffRoleCocinero => 'Cocinero';

  @override
  String get staffRoleMesero => 'Mesero';

  @override
  String staffBranch(int id) {
    return 'Sucursal #$id';
  }

  @override
  String get staffNoBranchTitle => 'Sin sucursal asignada';

  @override
  String get staffNoBranchMessage =>
      'Tu usuario no tiene sucursal asignada; usa el panel web.';

  @override
  String get staffProfileHint =>
      'Para cambiar tus datos o tu contraseña, usa el panel web.';

  @override
  String get menuCategoryEmptyTitle => 'Sin productos en esta categoría';

  @override
  String get menuCategoryEmptyMessage =>
      'Prueba con otra categoría o mira todo el menú.';

  @override
  String get menuShowAll => 'Ver todos';

  @override
  String get passwordNoEmail =>
      'No pudimos cargar tu correo. Reintenta para recibir el código.';

  @override
  String orderStepDone(String step) {
    return '$step: completado';
  }

  @override
  String orderStepCurrent(String step) {
    return '$step: estado actual';
  }

  @override
  String orderStepPending(String step) {
    return '$step: pendiente';
  }

  @override
  String cartBranch(String name) {
    return 'Pedido en $name';
  }

  @override
  String get staffRoundLeaveTitle => '¿Salir sin enviar la ronda?';

  @override
  String get staffRoundLeaveMessage =>
      'Se perderán los productos que agregaste.';

  @override
  String get staffRoundLeave => 'Salir';

  @override
  String get staffRoundStay => 'Seguir aquí';

  @override
  String get loading => 'Cargando';

  @override
  String get registerTermsLoading => 'Cargando términos y condiciones…';

  @override
  String get registerAcceptTermsHint =>
      'Acepta los términos y la política de datos para crear tu cuenta.';

  @override
  String get cartAddClosed => 'Cerrado';

  @override
  String get cartAddClosedHint =>
      'La sucursal está cerrada; no recibe pedidos ahora.';

  @override
  String get paymentCopyReference => 'Copiar referencia';

  @override
  String get paymentReferenceCopied => 'Referencia copiada';

  @override
  String recoverResendIn(int seconds) {
    return 'Reenviar código en $seconds s';
  }

  @override
  String get staffDelayed => 'Demorado';

  @override
  String get staffUrgent => 'Urgente';

  @override
  String get updateRequiredTitle => 'Actualiza SaborHub';

  @override
  String get updateRequiredMessage =>
      'Esta versión de la app ya no está disponible. Instala la última versión desde la tienda para seguir pidiendo.';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get updateOpenError =>
      'No se pudo abrir la tienda. Busca SaborHub en Google Play.';

  @override
  String get updateRecommendedMessage =>
      'Hay una versión nueva de SaborHub con mejoras. Te recomendamos actualizar.';

  @override
  String get updateLater => 'Ahora no';

  @override
  String get cartTotalNoteCashOnly =>
      'El total final lo calcula el restaurante con los precios vigentes. Por ahora el pago se hace en la caja del restaurante.';

  @override
  String get orderPayCashOnly =>
      'El pago con tarjeta no está disponible por ahora. Paga en la caja del restaurante.';

  @override
  String get crashReportsTitle => 'Enviar reportes de fallos';

  @override
  String get crashReportsSubtitle =>
      'Si la app falla, envía un reporte técnico sin tu nombre, correo ni identificación, para corregirlo.';

  @override
  String get pushChannelName => 'Pedidos';

  @override
  String get pushChannelDescription =>
      'Avisos del estado de tus pedidos y pagos.';

  @override
  String get pushSettingTitle => 'Avisos de mis pedidos';

  @override
  String get pushSettingSubtitle =>
      'Te avisamos cuando tu pedido o tu pago cambie de estado, aunque la app esté cerrada.';

  @override
  String get pushSettingBlocked =>
      'Están bloqueados en los ajustes del teléfono. Toca para abrirlos.';

  @override
  String get pushOrderUpdated => 'Tu pedido cambió de estado.';

  @override
  String get pushView => 'Ver';

  @override
  String get pushAskTitle => '¿Te avisamos cuando esté listo?';

  @override
  String get pushAskMessage =>
      'Recibe un aviso cuando tu pedido se confirme, esté listo o cambie el estado de tu pago, aunque tengas la app cerrada. Puedes desactivarlo en Perfil.';

  @override
  String get pushAskDecline => 'Ahora no';

  @override
  String get pushAskAccept => 'Activar avisos';

  @override
  String get loginOr => 'o';

  @override
  String get socialContinueWithGoogle => 'Continuar con Google';

  @override
  String get msgSocialSignInFailed =>
      'No se pudo entrar con Google. Inténtalo de nuevo.';

  @override
  String get msgSocialSignInUnavailable =>
      'El ingreso con Google no está disponible en este teléfono. Entra con tu correo y contraseña.';

  @override
  String get msgSocialSessionLost =>
      'Se cerró la sesión de Google. Vuelve a entrar con Google para continuar.';

  @override
  String get socialCompleteTitle => 'Completa tu registro';

  @override
  String socialCompleteSubtitle(String email) {
    return 'Entraste con Google como $email. Para terminar, confirma tus datos y acepta los términos.';
  }

  @override
  String get socialCompleteNoEmail =>
      'Entraste con Google. Para terminar, confirma tus datos y acepta los términos.';

  @override
  String get socialLinkTitle => 'Vincula tu cuenta';

  @override
  String socialLinkBody(String email) {
    return 'Ya tienes una cuenta en SaborHub con $email. Escribe tu contraseña una sola vez para vincularla con Google; después podrás entrar de las dos formas.';
  }

  @override
  String get socialLinkSubmit => 'Vincular y entrar';

  @override
  String get linkedProvidersTitle => 'Formas de entrar';

  @override
  String get linkedProviderGoogle => 'Google';

  @override
  String get linkedProviderLinked => 'Vinculado: puedes entrar con Google';

  @override
  String get linkedProviderUnlink => 'Desvincular';

  @override
  String get linkedProviderUnlinkTitle => '¿Desvincular Google?';

  @override
  String get linkedProviderUnlinkMessage =>
      'Ya no podrás entrar con Google. Seguirás entrando con tu correo y contraseña.';

  @override
  String get linkedProviderUnlinkNeedsPassword =>
      'Para desvincular Google primero crea una contraseña con «¿Olvidaste tu contraseña?» en el inicio de sesión.';

  @override
  String get linkedProviderUnlinked => 'Google desvinculado.';

  @override
  String get requiredFieldsLegend => '* Campo obligatorio';

  @override
  String fieldRequiredSemantics(String label) {
    return '$label, obligatorio';
  }

  @override
  String get passwordRequirementsTitle => 'Tu contraseña debe tener:';

  @override
  String get passwordReqLength => 'Al menos 8 caracteres';

  @override
  String get passwordReqUppercase => 'Una letra mayúscula (A–Z)';

  @override
  String get passwordReqNumber => 'Un número';

  @override
  String get passwordReqSpecial => 'Un carácter especial, por ejemplo # \$ ! _';

  @override
  String get passwordReqMatch => 'Las contraseñas coinciden';

  @override
  String passwordReqMet(String requirement) {
    return '$requirement: cumplido';
  }

  @override
  String passwordReqPending(String requirement) {
    return '$requirement: pendiente';
  }

  @override
  String get passwordReqAllMet => 'La contraseña cumple todos los requisitos.';

  @override
  String get msgPasswordRequirementsUnmet =>
      'La contraseña no cumple todos los requisitos de la lista.';

  @override
  String get privacyDeleteBodyGoogle =>
      'Esta acción no se puede deshacer. Tu cuenta no tiene contraseña: para confirmar, vuelve a entrar con Google.';

  @override
  String get privacyDeleteWithGoogle => 'Confirmar con Google';

  @override
  String get profileCreatePassword => 'Crear contraseña';

  @override
  String get profileCreatePasswordSubtitle =>
      'Para entrar también con tu correo, con un código enviado a tu correo';

  @override
  String get profilePasswordCreated =>
      'Contraseña creada. Ya puedes entrar con tu correo y contraseña.';

  @override
  String locationOpenUntil(String time) {
    return 'Abierto · cierra a las $time';
  }

  @override
  String locationClosedOpensToday(String time) {
    return 'Cerrado · abre hoy a las $time';
  }

  @override
  String locationClosedOpensTomorrow(String time) {
    return 'Cerrado · abre mañana a las $time';
  }

  @override
  String locationClosedOpensOnDay(String day, String time) {
    return 'Cerrado · abre el $day a las $time';
  }

  @override
  String get weekdayMonday => 'lunes';

  @override
  String get weekdayTuesday => 'martes';

  @override
  String get weekdayWednesday => 'miércoles';

  @override
  String get weekdayThursday => 'jueves';

  @override
  String get weekdayFriday => 'viernes';

  @override
  String get weekdaySaturday => 'sábado';

  @override
  String get weekdaySunday => 'domingo';

  @override
  String locationEtaWalkMinutes(int minutes) {
    return '≈ $minutes min a pie';
  }

  @override
  String locationEtaDriveMinutes(int minutes) {
    return '≈ $minutes min en auto';
  }

  @override
  String locationEtaDriveHours(int hours) {
    return '≈ $hours h en auto';
  }

  @override
  String locationEtaDriveHoursMinutes(int hours, int minutes) {
    return '≈ $hours h $minutes min en auto';
  }

  @override
  String locationsSheetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count locales',
      one: '1 local',
      zero: 'Sin locales',
    );
    return '$_temp0';
  }

  @override
  String get locationsSheetHandleCollapsed =>
      'Panel de locales contraído. Toca para ver más';

  @override
  String get locationsSheetHandleMedium =>
      'Panel de locales a mitad de pantalla. Toca para expandir';

  @override
  String get locationsSheetHandleExpanded =>
      'Panel de locales expandido. Toca para contraer';

  @override
  String get locationCardClose => 'Cerrar tarjeta del local';

  @override
  String get locationsFilterOpenNow => 'Abiertos ahora';

  @override
  String get locationsSearchHint => 'Buscar restaurante, sucursal o dirección';

  @override
  String get locationsSearchClear => 'Limpiar búsqueda';

  @override
  String get locationsFilterEmptyTitle => 'Sin resultados';

  @override
  String get locationsFilterEmptyMessage =>
      'No encontramos locales con esos filtros. Prueba ajustarlos o quitarlos.';

  @override
  String get locationsClearFilters => 'Quitar filtros';

  @override
  String get locationsMyLocation => 'Mi ubicación';

  @override
  String get locationsFitAll => 'Ver todos';

  @override
  String get locationsLocationUnavailable =>
      'Activa la ubicación o concede el permiso en los ajustes del teléfono para centrar el mapa en ti.';

  @override
  String cartItemRemoved(String name) {
    return 'Se quitó $name del carrito';
  }

  @override
  String cartRemoveProduct(String name) {
    return 'Quitar $name del carrito';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get menuOfflineNotice =>
      'Sin conexión. Estás viendo el menú guardado; reconéctate para pedir.';

  @override
  String get cartAddOffline => 'Sin conexión';

  @override
  String get cartAddOfflineHint =>
      'Sin conexión; reconéctate para pedir con precios vigentes.';

  @override
  String get staffSuspendedTitle =>
      'Tu restaurante está suspendido. Los clientes no pueden hacer pedidos.';

  @override
  String staffSuspendedReason(String reason) {
    return 'Mensaje de la plataforma: $reason';
  }

  @override
  String staffSuspendedSince(String date) {
    return 'Suspendido desde el $date';
  }

  @override
  String get staffRoleSuperadmin => 'Superadministrador';

  @override
  String get staffRoleAdminRestaurante => 'Administrador de restaurante';

  @override
  String get staffScopePlatform => 'Toda la plataforma';

  @override
  String get staffScopeRestaurant => 'Todas las sucursales de tu restaurante';

  @override
  String get staffProfileHintManagement =>
      'La gestión completa está en el panel web. Para cambiar tus datos o tu contraseña, usa también el panel web.';

  @override
  String get staffNavRestaurants => 'Restaurantes';

  @override
  String staffMembershipExpiring(String date) {
    return 'La membresía de tu restaurante vence el $date. Renuévala con la plataforma para evitar la suspensión.';
  }

  @override
  String staffMembershipExpired(String date) {
    return 'La membresía de tu restaurante venció el $date. Renuévala con la plataforma para evitar la suspensión.';
  }

  @override
  String get platformTitle => 'Restaurantes';

  @override
  String get platformSearchHint => 'Buscar restaurante';

  @override
  String get platformSummaryOverdue => 'Vencidas';

  @override
  String get platformSummaryDueSoon => 'Por vencer';

  @override
  String get platformSummarySuspended => 'Suspendidos';

  @override
  String get platformFilterAll => 'Todos';

  @override
  String get platformFilterOverdue => 'Vencidas';

  @override
  String get platformFilterDueSoon => 'Por vencer';

  @override
  String get platformFilterUpToDate => 'Al día';

  @override
  String get platformFilterNoDate => 'Sin fecha';

  @override
  String get platformFilterSuspended => 'Suspendidos';

  @override
  String get platformMembershipUpToDate => 'Al día';

  @override
  String get platformMembershipNoDate => 'Sin fecha';

  @override
  String platformMembershipDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vence en $days días',
      one: 'Vence en 1 día',
      zero: 'Vence hoy',
    );
    return '$_temp0';
  }

  @override
  String platformMembershipOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Venció hace $days días',
      one: 'Venció hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String platformExpiresOn(String date) {
    return 'Vence el $date';
  }

  @override
  String get platformNoExpiry => 'Sin fecha de vencimiento';

  @override
  String platformBranchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sucursales',
      one: '1 sucursal',
      zero: 'Sin sucursales',
    );
    return '$_temp0';
  }

  @override
  String get platformStatusActive => 'Activo';

  @override
  String get platformStatusSuspended => 'Suspendido';

  @override
  String platformReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get platformEmptyTitle => 'Aún no hay restaurantes';

  @override
  String get platformEmptyMessage =>
      'Cuando se creen restaurantes en la plataforma aparecerán aquí.';

  @override
  String get platformNoResultsTitle => 'Sin resultados';

  @override
  String get platformNoResultsMessage =>
      'Prueba con otro filtro o con otra búsqueda.';

  @override
  String get platformClearFilters => 'Quitar filtros';

  @override
  String get platformDetailTitle => 'Restaurante';

  @override
  String get platformSectionData => 'Datos';

  @override
  String get platformFieldRuc => 'RUC';

  @override
  String get platformFieldPhone => 'Teléfono';

  @override
  String get platformFieldEmail => 'Correo';

  @override
  String get platformSectionMembership => 'Membresía';

  @override
  String get platformSectionBranches => 'Sucursales';

  @override
  String get platformBranchActive => 'Activa';

  @override
  String get platformBranchInactive => 'Inactiva';

  @override
  String get platformBranchesEmpty => 'Este restaurante no tiene sucursales.';

  @override
  String get platformBranchesError =>
      'No se pudieron cargar las sucursales. Desliza hacia abajo para reintentar.';

  @override
  String get platformActionRenew => 'Renovar';

  @override
  String get platformActionChangeExpiry => 'Cambiar vencimiento';

  @override
  String get platformActionSuspend => 'Suspender';

  @override
  String get platformActionReactivate => 'Reactivar';

  @override
  String get platformSaved => 'Cambios guardados';

  @override
  String get platformRenewTitle => 'Renovar membresía';

  @override
  String platformRenewMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String platformRenewResult(String date) {
    return 'Nuevo vencimiento: $date';
  }

  @override
  String get platformRenewConfirm => 'Renovar';

  @override
  String get platformExpiryTitle => 'Vencimiento de la membresía';

  @override
  String get platformExpiryRemove => 'Quitar fecha';

  @override
  String get platformSuspendTitle => 'Suspender restaurante';

  @override
  String get platformSuspendMessage =>
      'Los clientes no podrán hacer pedidos en sus sucursales hasta que lo reactives.';

  @override
  String get platformSuspendReasonLabel => 'Motivo (opcional)';

  @override
  String get platformReasonExpired => 'Membresía vencida';

  @override
  String get platformReasonUnpaid => 'Pago mensual pendiente';

  @override
  String get platformReasonBreach => 'Incumplimiento de contrato';

  @override
  String get platformSuspendConfirm => 'Suspender';

  @override
  String platformReactivateTitle(String name) {
    return '¿Reactivar $name?';
  }

  @override
  String get platformReactivateMessage =>
      'Volverá a recibir pedidos de clientes.';

  @override
  String get platformReactivateConfirm => 'Reactivar';

  @override
  String get platformSuspendedByMembership =>
      'Suspendido automáticamente: membresía vencida';

  @override
  String get platformRenewedReactivated =>
      'Membresía renovada y restaurante reactivado';

  @override
  String platformRenewedStillSuspended(String reason) {
    return 'Membresía renovada. Sigue suspendido por: $reason';
  }

  @override
  String get platformRenewedStillSuspendedNoReason =>
      'Membresía renovada. Sigue suspendido.';

  @override
  String get platformRenewWillReactivate =>
      'Al renovar se reactivará automáticamente.';

  @override
  String get platformRenewNoReactivate =>
      'Está suspendido por otro motivo: renovar no lo reactiva.';

  @override
  String get msgEnterRestaurantName => 'Ingresa el nombre del restaurante.';

  @override
  String get msgEnterBranchName => 'Ingresa el nombre de la sucursal.';

  @override
  String get msgEnterAddress => 'Ingresa la dirección.';

  @override
  String get msgInvalidRuc => 'El RUC debe tener 13 dígitos.';

  @override
  String get msgFieldTooLong => 'El texto es demasiado largo.';

  @override
  String get msgInvalidLatitude =>
      'La latitud debe ser un número entre -90 y 90.';

  @override
  String get msgInvalidLongitude =>
      'La longitud debe ser un número entre -180 y 180.';

  @override
  String get msgCoordinatesTogether =>
      'Ingresa la latitud y la longitud, o deja ambas vacías.';

  @override
  String get platformNewRestaurant => 'Nuevo restaurante';

  @override
  String get platformFormEditTitle => 'Editar restaurante';

  @override
  String get platformFormName => 'Nombre';

  @override
  String get platformFormRuc => 'RUC (opcional)';

  @override
  String get platformFormRucHelper => '13 dígitos';

  @override
  String get platformFormPhone => 'Teléfono (opcional)';

  @override
  String get platformFormEmail => 'Correo (opcional)';

  @override
  String get platformFormCreateRestaurant => 'Crear restaurante';

  @override
  String get platformFormSave => 'Guardar cambios';

  @override
  String get platformFormCreated => 'Creado correctamente';

  @override
  String get platformDiscardTitle => '¿Descartar los cambios?';

  @override
  String get platformDiscardMessage =>
      'Si sales ahora perderás lo que escribiste.';

  @override
  String get platformDiscardKeep => 'Seguir editando';

  @override
  String get platformDiscardConfirm => 'Descartar';

  @override
  String get platformActionEditData => 'Editar datos';

  @override
  String get platformActionAddBranch => 'Agregar sucursal';

  @override
  String get platformActionCreateAdmin => 'Crear administrador';

  @override
  String get platformBranchFormTitle => 'Nueva sucursal';

  @override
  String get platformBranchFormName => 'Nombre de la sucursal';

  @override
  String get platformBranchFormAddress => 'Dirección';

  @override
  String get platformBranchFormPhone => 'Teléfono (opcional)';

  @override
  String get platformBranchFormCreate => 'Crear sucursal';

  @override
  String get platformLocationTitle => 'Ubicación en el mapa';

  @override
  String get platformLocationHint =>
      'Toca el mapa para colocar el marcador o escribe las coordenadas. Es opcional: sin ubicación la sucursal no aparece en el mapa de la app.';

  @override
  String get platformLocationLatitude => 'Latitud';

  @override
  String get platformLocationLongitude => 'Longitud';

  @override
  String get platformLocationUseMine => 'Usar mi ubicación';

  @override
  String get platformLocationLocating => 'Buscando tu ubicación…';

  @override
  String get platformLocationUnavailable =>
      'No pudimos obtener tu ubicación. Revisa el permiso y el GPS.';

  @override
  String get platformLocationMapSemantics =>
      'Mapa para elegir la ubicación. Toca un punto para mover el marcador.';

  @override
  String get platformLocationMarkerSemantics => 'Marcador de la sucursal';

  @override
  String get platformAdminFormTitle => 'Nuevo administrador';

  @override
  String get platformAdminFormCargo => 'Cargo: administrador del restaurante';

  @override
  String get platformAdminFormIdentification => 'Identificación';

  @override
  String get platformAdminFormNames => 'Nombres';

  @override
  String get platformAdminFormSurnames => 'Apellidos';

  @override
  String get platformAdminFormEmail => 'Correo electrónico';

  @override
  String get platformAdminFormPhone => 'Teléfono (opcional)';

  @override
  String get platformAdminFormPassword => 'Contraseña inicial';

  @override
  String get platformAdminFormCreate => 'Crear administrador';

  @override
  String get platformSectionAdmins => 'Administradores';

  @override
  String get platformAdminsEmpty =>
      'Este restaurante aún no tiene administrador.';

  @override
  String get platformAdminsError =>
      'No se pudieron cargar los administradores. Desliza hacia abajo para reintentar.';

  @override
  String get msgEnterAdminIdentification => 'Ingresa la identificación.';

  @override
  String get msgEnterAdminNames => 'Ingresa los nombres.';

  @override
  String get msgEnterAdminSurnames => 'Ingresa los apellidos.';

  @override
  String get msgEnterAdminEmail => 'Ingresa el correo electrónico.';

  @override
  String branchRatingLabel(String rating, int count) {
    return '$rating ★ ($count)';
  }

  @override
  String branchRatingSemantics(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calificaciones',
      one: '$count calificación',
    );
    return '$rating de 5 estrellas, $_temp0';
  }

  @override
  String get cuisineMariscos => 'Mariscos';

  @override
  String get cuisineComidaTipica => 'Comida típica';

  @override
  String get cuisineParrilla => 'Parrilla';

  @override
  String get cuisinePollo => 'Pollo';

  @override
  String get cuisinePizza => 'Pizza';

  @override
  String get cuisineHamburguesas => 'Hamburguesas';

  @override
  String get cuisineComidaRapida => 'Comida rápida';

  @override
  String get cuisineCafeteria => 'Cafetería';

  @override
  String get cuisinePostres => 'Postres';

  @override
  String get cuisineVegetariana => 'Vegetariana';

  @override
  String get cuisineInternacional => 'Internacional';

  @override
  String get cuisineBebidas => 'Bebidas';

  @override
  String recommendationsTitle(String query) {
    return 'Recomendados para «$query»';
  }

  @override
  String get orderRateTitle => '¿Cómo estuvo tu pedido?';

  @override
  String get orderRateSubmit => 'Enviar calificación';

  @override
  String get orderRateThanks => '¡Gracias por tu calificación!';

  @override
  String orderRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrellas',
      one: '1 estrella',
    );
    return 'Calificaste con $_temp0';
  }

  @override
  String ratingStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrellas',
      one: '1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get msgPickupTooSoon =>
      'Elige una hora con al menos 15 minutos de anticipación.';

  @override
  String get msgPickupTooFar =>
      'Solo puedes programar el retiro dentro de las próximas 24 horas.';

  @override
  String get msgPickupOutsideHours =>
      'El local está cerrado a esa hora. Elige una hora dentro de su horario.';

  @override
  String get msgPickupClosedNow =>
      'El local está cerrado ahora. Programa una hora de retiro.';

  @override
  String get msgReorderNothing =>
      'Ningún producto de ese pedido está disponible ahora.';

  @override
  String get cartPickupTitle => '¿Cuándo lo retiras?';

  @override
  String get cartPickupAsap => 'Lo antes posible';

  @override
  String get cartPickupSchedule => 'Programar';

  @override
  String cartPickupAsapReady(int minutes) {
    return 'Listo en unos $minutes min';
  }

  @override
  String get cartPickupAsapPlain => 'Lo preparan apenas llegue tu pedido.';

  @override
  String get cartPickupClosedNow =>
      'Este local está cerrado ahora. Programa una hora de retiro.';

  @override
  String cartPickupChosen(String when) {
    return 'Retiro: $when';
  }

  @override
  String get cartPickupChange => 'Cambiar hora';

  @override
  String get cartPickupToday => 'Hoy';

  @override
  String get cartPickupTomorrow => 'Mañana';

  @override
  String cartPickupWhen(String day, String time) {
    return '$day a las $time';
  }

  @override
  String get cartPickupPickerTitle => 'Hora de retiro';

  @override
  String cartPickupPickTime(String time) {
    return 'Elegir hora: $time';
  }

  @override
  String get cartPickupConfirm => 'Confirmar';

  @override
  String get cartPickupHint => 'Entre 15 minutos y 24 horas desde ahora.';

  @override
  String get cartNoteAdd => 'Agregar nota';

  @override
  String get cartNoteEdit => 'Editar nota';

  @override
  String get cartNoteTitle => 'Nota para la cocina';

  @override
  String get cartNoteHint => 'Ej.: sin cebolla';

  @override
  String get cartNoteSave => 'Guardar';

  @override
  String get cartNoteRemove => 'Quitar nota';

  @override
  String noteLabel(String note) {
    return 'Nota: $note';
  }

  @override
  String get orderReorder => 'Pedir de nuevo';

  @override
  String get orderReorderBusy => 'Preparando tu carrito…';

  @override
  String reorderAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregamos $count productos',
      one: 'Agregamos 1 producto',
    );
    return '$_temp0';
  }

  @override
  String reorderUnavailable(String names) {
    return 'No disponibles: $names';
  }

  @override
  String reorderPriceChanged(String names) {
    return 'Cambió el precio de $names';
  }

  @override
  String reorderAdjusted(String names) {
    return 'Ajustamos la cantidad de $names';
  }

  @override
  String get reorderDismiss => 'Cerrar resumen';

  @override
  String orderPickupAt(String when) {
    return 'Retiro programado: $when';
  }

  @override
  String orderReadyEstimate(String time) {
    return 'Listo aprox. a las $time';
  }

  @override
  String staffPickupAt(String time) {
    return 'Retira a las $time';
  }

  @override
  String staffPickupAtDay(String day, String time) {
    return 'Retira $day a las $time';
  }

  @override
  String staffNoteLabel(String note) {
    return 'Nota: $note';
  }

  @override
  String branchEstimateLabel(int minutes) {
    return '~$minutes min';
  }

  @override
  String branchEstimateSemantics(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    return 'Tiempo estimado $_temp0';
  }

  @override
  String get menuSearchLabel => 'Buscar en el menú';

  @override
  String get menuSearchClear => 'Limpiar búsqueda';

  @override
  String menuSearchEmptyTitle(String query) {
    return 'No encontramos «$query»';
  }

  @override
  String get menuSearchEmptyMessage => 'Prueba con otro nombre o ingrediente.';

  @override
  String get menuSearchOtherCategoriesMessage =>
      'Hay coincidencias en otras categorías del menú.';

  @override
  String get menuSearchAllCategories => 'Ver en todas las categorías';

  @override
  String get favoritesChip => 'Favoritos';

  @override
  String get favoriteAdd => 'Agregar a favoritos';

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String get favoriteAdded => 'Guardado en favoritos';

  @override
  String get favoriteRemoved => 'Quitado de favoritos';

  @override
  String get menuFavoritesEmptyTitle => 'Aún no tienes favoritos aquí';

  @override
  String get menuFavoritesEmptyMessage =>
      'Toca el corazón de un producto para guardarlo aquí';

  @override
  String get locationsFavoritesEmptyTitle => 'Aún no tienes locales favoritos';

  @override
  String get locationsFavoritesEmptyMessage =>
      'Toca el corazón de un local para guardarlo aquí.';

  @override
  String get orderPickupCodeTitle => 'Tu código de retiro';

  @override
  String get orderPickupCodeHint => 'Dilo en caja al retirar';

  @override
  String orderPickupCodeSemantics(String digits) {
    return 'Tu código de retiro: $digits. Dilo en caja al retirar.';
  }

  @override
  String orderPickupCodeShort(String code) {
    return 'Código de retiro: $code';
  }

  @override
  String get staffPickupCodeTitle => 'Código de retiro';

  @override
  String staffPickupCodeMessage(int id) {
    return 'Pide al cliente el código de 4 dígitos del pedido n.º $id.';
  }

  @override
  String get staffPickupCodeLabel => 'Código de 4 dígitos';

  @override
  String get staffPickupCodeConfirm => 'Entregar';

  @override
  String get staffPickupCodeFormat => 'Escribe los 4 dígitos.';

  @override
  String get staffPickupCodeCancel => 'Cancelar';

  @override
  String get msgPickupCodeRequired => 'Pide al cliente su código de retiro.';

  @override
  String get staffNavProducts => 'Productos';

  @override
  String get staffProductsTitle => 'Productos';

  @override
  String get staffProductsSearch => 'Buscar producto';

  @override
  String get staffProductsEmpty => 'Esta sucursal no tiene productos.';

  @override
  String staffProductsNoMatch(String query) {
    return 'Ningún producto coincide con «$query».';
  }

  @override
  String get staffProductsHint =>
      'Apaga un producto cuando se acabe: los clientes dejan de verlo en el menú.';

  @override
  String get staffProductAvailable => 'Disponible';

  @override
  String get staffProductUnavailable => 'Agotado';

  @override
  String get staffPauseAction => 'Pausar pedidos';

  @override
  String get staffPauseSheetTitle => 'Pausar pedidos';

  @override
  String get staffPauseSheetMessage =>
      'Los clientes no podrán pedir en línea durante este tiempo.';

  @override
  String staffPauseMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get staffPauseReasonLabel => 'Motivo (opcional)';

  @override
  String get staffPauseConfirm => 'Pausar';

  @override
  String staffPausedBanner(String time) {
    return 'Pedidos pausados hasta $time';
  }

  @override
  String get staffPauseResume => 'Reanudar';

  @override
  String get staffPauseResumed => 'Pedidos reanudados.';

  @override
  String branchPausedUntil(String time) {
    return 'No recibe pedidos hasta las $time';
  }

  @override
  String cartPickupPausedNow(String time) {
    return 'Este local no recibe pedidos hasta las $time. Programa tu retiro después de la pausa.';
  }

  @override
  String get msgPickupBranchPaused =>
      'El local pausó los pedidos por ahora. Programa una hora de retiro después de la pausa.';

  @override
  String get msgPickupBeforePauseEnds =>
      'Elige una hora posterior al fin de la pausa.';

  @override
  String get staffNewOrderSoundTitle => 'Sonido de pedidos nuevos';

  @override
  String get staffNewOrderSoundSubtitle =>
      'Suena y vibra cuando llega un pedido nuevo a tu cola.';

  @override
  String get newOrderChannelName => 'Pedidos nuevos';

  @override
  String get newOrderChannelDescription =>
      'Aviso con sonido cuando llega un pedido nuevo al local.';

  @override
  String newOrderNotificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pedidos nuevos',
      one: 'Pedido nuevo',
    );
    return '$_temp0';
  }

  @override
  String get newOrderNotificationBody => 'Revisa la cola de pedidos.';

  @override
  String get staffPickupCodeSkip => 'Entregar sin código';

  @override
  String get staffPickupCodeSkipConfirm =>
      'Confirma que verificaste el pedido con el cliente';

  @override
  String get staffPickupCodeBlocked =>
      'Pide a un administrador que entregue este pedido';

  @override
  String get staffPickupCodeSkipAccept => 'Confirmar';

  @override
  String get staffDelayNoticeTag => 'Sin confirmar';

  @override
  String get staffDelayNoticeSemantics => 'Pedido demorado: aún sin confirmar';

  @override
  String get staffDelayAlertsTitle => 'Avisos de pedidos demorados';

  @override
  String get staffDelayAlertsSubtitle =>
      'Te avisamos cuando un pedido lleve varios minutos sin confirmar, aunque la app esté cerrada.';

  @override
  String get staffDelayAskTitle => '¿Te avisamos de pedidos demorados?';

  @override
  String get staffDelayAskMessage =>
      'Recibe un aviso cuando un pedido de tu sucursal lleve varios minutos sin confirmar, aunque tengas la app cerrada. Puedes desactivarlo en Perfil.';

  @override
  String get staffDelayPushFallback => 'Hay un pedido demorado sin confirmar.';

  @override
  String get msgEnterAddressAlias =>
      'Ingresa un nombre para la dirección, por ejemplo Casa.';

  @override
  String get msgEnterAddressStreet => 'Ingresa la calle o dirección.';

  @override
  String get msgAddressAliasTooLong =>
      'El nombre no puede superar 40 caracteres.';

  @override
  String get msgAddressStreetTooLong =>
      'La calle no puede superar 200 caracteres.';

  @override
  String get msgAddressReferenceTooLong =>
      'La referencia no puede superar 200 caracteres.';

  @override
  String get msgAddressLocationRequired => 'Elige un punto en el mapa.';

  @override
  String get msgDeliveryAddressRequired => 'Elige una dirección de entrega.';

  @override
  String get msgDeliveryQuoteRequired =>
      'Espera la cotización del envío antes de pedir.';

  @override
  String get msgDeliveryUnavailable =>
      'El envío a domicilio no está disponible para este pedido.';

  @override
  String get msgDeliveryBranchClosed => 'Este local está cerrado ahora.';

  @override
  String get msgDeliveryBranchPaused =>
      'El local pausó los pedidos por ahora. Intenta cuando reanude.';

  @override
  String get profileAddresses => 'Mis direcciones';

  @override
  String get profileAddressesSubtitle =>
      'Direcciones guardadas para envíos a domicilio';

  @override
  String get addressesTitle => 'Mis direcciones';

  @override
  String get addressesEmptyTitle => 'Aún no tienes direcciones';

  @override
  String get addressesEmptyMessage =>
      'Guarda tu dirección para pedir a domicilio.';

  @override
  String get addressesAdd => 'Agregar dirección';

  @override
  String addressesLimitReached(int max) {
    return 'Alcanzaste el máximo de $max direcciones. Elimina una para agregar otra.';
  }

  @override
  String get addressesEdit => 'Editar dirección';

  @override
  String get addressesDelete => 'Eliminar dirección';

  @override
  String get addressesDeleteConfirmTitle => '¿Eliminar esta dirección?';

  @override
  String addressesDeleteConfirmMessage(String alias) {
    return 'Se eliminará «$alias». Tus pedidos anteriores conservarán su dirección.';
  }

  @override
  String get addressesDeleted => 'Dirección eliminada';

  @override
  String get addressesSaved => 'Dirección guardada';

  @override
  String get addressFormNewTitle => 'Nueva dirección';

  @override
  String get addressFormEditTitle => 'Editar dirección';

  @override
  String get addressFormAlias => 'Nombre (ej. Casa, Trabajo)';

  @override
  String get addressFormStreet => 'Calle y número';

  @override
  String get addressFormReference => 'Referencia (opcional)';

  @override
  String get addressFormReferenceHint => 'Edificio, piso, color de casa...';

  @override
  String get addressFormMapTitle => 'Ubicación en el mapa';

  @override
  String get addressFormMapHint =>
      'Mueve el mapa para ubicar el pin en tu punto de entrega.';

  @override
  String get addressFormMapSemantics => 'Mapa para elegir tu punto de entrega';

  @override
  String get addressFormPrivacyNotice =>
      'Tu ubicación solo se envía si guardas esta dirección.';

  @override
  String get addressFormSave => 'Guardar dirección';

  @override
  String get addressFormSaveChanges => 'Guardar cambios';

  @override
  String branchDeliveryCost(String cost) {
    return 'Envío a domicilio: $cost';
  }

  @override
  String get cartModeDelivery => 'A domicilio';

  @override
  String get cartDeliveryAddressTitle => 'Dirección de entrega';

  @override
  String get cartDeliveryAddressEmpty =>
      'Agrega una dirección para recibir tu pedido.';

  @override
  String get cartDeliveryAddressSelect => 'Elegir dirección';

  @override
  String get cartDeliveryAddressChange => 'Cambiar';

  @override
  String get cartDeliveryAddressSheetTitle => 'Elige una dirección';

  @override
  String get cartDeliveryQuoting => 'Calculando envío...';

  @override
  String get cartDeliveryNoService =>
      'Esta sucursal no tiene envío a domicilio disponible por ahora.';

  @override
  String cartDeliveryOutOfRange(String distance) {
    return 'Fuera de cobertura (a $distance km de la sucursal).';
  }

  @override
  String get cartDeliveryOutOfRangePlain =>
      'Tu dirección está fuera de la zona de cobertura.';

  @override
  String cartDeliveryBelowMinimum(String missing, String minimum) {
    return 'Te faltan $missing para el mínimo de $minimum.';
  }

  @override
  String get cartDeliveryUnavailable =>
      'El envío no está disponible para esta dirección.';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartDeliveryFee => 'Envío';

  @override
  String get cartDeliveryPaymentNote =>
      'Paga con tarjeta antes de que salga tu pedido, o en efectivo al recibirlo.';

  @override
  String get cartDeliveryPaymentNoteCashOnly =>
      'Paga en efectivo al recibir tu pedido.';

  @override
  String cartDeliveryPausedNow(String time) {
    return 'Este local no recibe pedidos hasta las $time.';
  }

  @override
  String get cartDeliveryClosedNow => 'Este local está cerrado ahora.';

  @override
  String get orderStatusEnCamino => 'En camino';

  @override
  String get orderStatusListoDelivery => 'Listo para envío';

  @override
  String get orderStatusUnknown => 'En proceso';

  @override
  String get orderModalityUnknown => 'Pedido';

  @override
  String get orderDeliveryAddressTitle => 'Dirección de entrega';

  @override
  String orderArrivalEstimate(String time) {
    return 'Llegada aprox. a las $time';
  }

  @override
  String get orderDeliveryCodeHint =>
      'Dale este código al repartidor cuando recibas tu pedido';

  @override
  String orderDeliveryCodeSemantics(String digits) {
    return 'Tu código de retiro: $digits. Dale este código al repartidor cuando recibas tu pedido.';
  }

  @override
  String get orderPayCardDeliveryHint =>
      'Puedes pagar con tarjeta antes de que salga tu pedido, o en efectivo al recibirlo.';

  @override
  String get orderPayCashDeliveryOnly =>
      'El pago con tarjeta no está disponible por ahora. Paga en efectivo al recibir tu pedido.';

  @override
  String get staffNavDeliveries => 'Entregas';

  @override
  String get staffRoleRepartidor => 'Repartidor';

  @override
  String get staffDelivery => 'Domicilio';

  @override
  String get staffWaitingDriver => 'Esperando repartidor';

  @override
  String staffDriverAssigned(String name) {
    return 'Repartidor: $name';
  }

  @override
  String get staffDriverAssignedGeneric => 'Repartidor asignado';

  @override
  String get deliveriesTitle => 'Entregas';

  @override
  String get deliveriesMineSection => 'Mis entregas';

  @override
  String get deliveriesAvailableSection => 'Disponibles';

  @override
  String get deliveriesMineEmpty => 'Aún no tienes entregas asignadas.';

  @override
  String get deliveriesAvailableEmpty =>
      'No hay entregas disponibles por ahora.';

  @override
  String get deliveriesEmptyTitle => 'Sin entregas por ahora';

  @override
  String get deliveriesEmptyMessage =>
      'Aquí verás los pedidos a domicilio listos para repartir.';

  @override
  String get deliveriesOfflineBanner =>
      'Sin conexión. Mostrando la última lista disponible.';

  @override
  String deliveryDistanceKm(String km) {
    return '$km km';
  }

  @override
  String deliveryDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String get deliveryReadyNow => 'Listo hace un momento';

  @override
  String deliveryReadyMinutes(int minutes) {
    return 'Listo hace $minutes min';
  }

  @override
  String deliveryReadyHours(int hours, int minutes) {
    return 'Listo hace $hours h $minutes min';
  }

  @override
  String get deliveryPaidBadge => 'Ya pagado';

  @override
  String deliveryCollectCash(String amount) {
    return 'Cobrar en efectivo: $amount';
  }

  @override
  String get deliveryAddressHiddenHint => 'Verás la dirección al tomarlo';

  @override
  String get deliveryActionTake => 'Tomar';

  @override
  String get deliveryActionDirections => 'Cómo llegar';

  @override
  String get deliveryActionCall => 'Llamar';

  @override
  String get deliveryActionStartRoute => 'Salir a entregar';

  @override
  String get deliveryActionComplete => 'Entregar';

  @override
  String deliveryStartConfirmTitle(int id) {
    return '¿Salir a entregar el pedido #$id?';
  }

  @override
  String get deliveryStartConfirmMessage =>
      'Avisaremos al cliente que su pedido va en camino.';

  @override
  String get deliveryStartConfirmAccept => 'Salir a entregar';

  @override
  String deliveryCashCheckbox(String amount) {
    return 'Recibí $amount en efectivo';
  }

  @override
  String get deliveryCodeBlocked =>
      'Pide a un administrador que cierre esta entrega';

  @override
  String get deliveryAlreadyPaidNotice =>
      'Este pedido ya está pagado. Confirma de nuevo sin cobrar.';

  @override
  String get deliveryCashRequiredNotice =>
      'Este pedido requiere cobro en efectivo. Marca la casilla y confirma.';

  @override
  String get deliveryDirectionsError => 'No se pudo abrir el mapa.';

  @override
  String get deliveryCallError => 'No se pudo abrir el marcador telefónico.';

  @override
  String get deliveryCompleted => 'Entrega registrada';
}
