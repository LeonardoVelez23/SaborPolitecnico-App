/// Rutas de la app.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/registro';
  static const String recoverPassword = '/recuperar-contrasenia';

  // Pestañas de la barra inferior.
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

  /// Dentro de Perfil: editar datos y cambiar la contraseña (RF-06).
  static const String editProfile = '/perfil/editar';
  static const String changePassword = '/perfil/contrasenia';

  /// Términos (`terminos`) o política de datos (`privacidad`).
  static const String legal = '/legal/:tipo';
  static String legalDocument(String tipo) => '/legal/$tipo';

  /// Rutas solo para quien no tiene sesión.
  static const Set<String> public = {login, register, recoverPassword};

  /// Rutas que se abren con o sin sesión (textos legales).
  static bool isOpen(String location) => location.startsWith('/legal/');
}
