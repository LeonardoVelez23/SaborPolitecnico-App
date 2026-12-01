/// Nombres de los parámetros de Remote Config (DERCAS 13.5). Deben coincidir
/// con `firebase/remoteconfig.template.json`.
abstract final class RemoteConfigKeys {
  static const String minimumAndroid = 'version_minima_android';
  static const String minimumIos = 'version_minima_ios';
  static const String recommendedAndroid = 'version_recomendada_android';
  static const String recommendedIos = 'version_recomendada_ios';
  static const String cardPayment = 'pago_tarjeta_activo';
  static const String noticeActive = 'aviso_activo';
  static const String noticeText = 'aviso_texto';
  static const String ordersRefresh = 'intervalo_pedidos_segundos';

  /// Valores por defecto de la app (los mismos de la plantilla).
  static const Map<String, Object> defaults = {
    minimumAndroid: 0,
    minimumIos: 0,
    recommendedAndroid: 0,
    recommendedIos: 0,
    cardPayment: true,
    noticeActive: false,
    noticeText: '',
    ordersRefresh: 3,
  };
}
