import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';

/// Rutas de la app.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/registro';
  static const String recoverPassword = '/recuperar-contrasenia';

  /// Tras "Continuar con Google": completar el registro (RF-50, extra
  /// `SocialProfile`) o vincular la cuenta existente (RF-51, extra correo).
  static const String completeRegistration = '/registro/completar';
  static const String linkAccount = '/vincular-cuenta';

  /// Actualización obligatoria (RF-52): no se puede salir de ella.
  static const String update = '/actualizar';

  // Pestañas de la barra inferior.
  static const String locations = '/locales';
  static const String menu = '/menu';
  static const String cart = '/carrito';
  static const String orders = '/pedidos';
  static const String profile = '/perfil';

  /// Dentro del menú: elegir restaurante y sucursal (RF-37).
  static const String branches = '/menu/sucursales';

  /// Detalle de un pedido, dentro de Mis pedidos (RF-28).
  static String orderDetail(int id) => '$orders/$id';

  /// Resultado del pago de un pedido: monto, referencia y estado (RF-22).
  /// La página de retorno de Payphone vuelve a la app con esta ruta.
  static String paymentResult(int id) => '$orders/$id/pago';

  /// Dentro de Perfil: ver y descargar mis datos, eliminar la cuenta.
  static const String privacy = '/perfil/privacidad';

  /// Dentro de Perfil: historial de pagos del cliente.
  static const String payments = '/perfil/pagos';

  /// Detalle del pedido abierto desde Mis pagos: queda en la pestaña Perfil
  /// para que Atrás vuelva al historial (UX-18).
  static String paymentOrderDetail(int id) => '$payments/$id';

  /// Dentro de Perfil: editar datos y cambiar la contraseña (RF-06).
  static const String editProfile = '/perfil/editar';
  static const String changePassword = '/perfil/contrasenia';

  /// Dentro de Perfil: direcciones guardadas para envíos a domicilio (M14).
  static const String addresses = '/perfil/direcciones';
  static const String addressNew = '/perfil/direcciones/nueva';
  static String addressEdit(int id) => '$addresses/$id/editar';

  /// Términos (`terminos`) o política de datos (`privacidad`).
  static const String legal = '/legal/:tipo';
  static String legalDocument(String tipo) => '/legal/$tipo';

  // Personal (RF-54): cada pestaña de [StaffTab] en `/personal/<pestaña>`.
  static const String staff = '/personal';

  static String staffTab(StaffTab tab) => '$staff/${tab.name}';

  /// Detalle de un restaurante (superadmin).
  static String staffRestaurant(int id) =>
      '${staffTab(StaffTab.restaurantes)}/$id';

  /// Formularios del superadmin sobre restaurantes.
  static String get staffRestaurantNew =>
      '${staffTab(StaffTab.restaurantes)}/nuevo';
  static String staffRestaurantEdit(int id) => '${staffRestaurant(id)}/editar';
  static String staffRestaurantBranchNew(int id) =>
      '${staffRestaurant(id)}/sucursal';
  static String staffRestaurantAdminNew(int id) =>
      '${staffRestaurant(id)}/administrador';

  /// Pedidos abiertos de una mesa y su "Nueva ronda".
  static String staffTable(int id) => '${staffTab(StaffTab.mesas)}/$id';
  static String staffTableRound(int id) => '${staffTable(id)}/ronda';

  static bool isStaff(String location) =>
      location == staff || location.startsWith('$staff/');

  /// Pestaña del personal de [location]; `null` si no es una ruta del
  /// personal o la pestaña no existe.
  static StaffTab? staffTabOf(String location) {
    if (!isStaff(location)) return null;
    final segments = Uri.parse(location).pathSegments;
    if (segments.length < 2) return null;
    return StaffTab.values.where((t) => t.name == segments[1]).firstOrNull;
  }

  /// Rutas solo para quien no tiene sesión.
  static const Set<String> public = {
    login,
    register,
    recoverPassword,
    completeRegistration,
    linkAccount,
  };

  /// Rutas que se abren con o sin sesión (textos legales).
  static bool isOpen(String location) => location.startsWith('/legal/');
}
