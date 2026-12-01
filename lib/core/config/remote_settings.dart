import 'package:equatable/equatable.dart';

/// Configuración remota de la app (RF-52, RF-53). Solo cambia la interfaz:
/// las reglas, los precios y los permisos los aplica el backend (RN-35).
class RemoteSettings extends Equatable {
  const RemoteSettings({
    this.minimumBuild = 0,
    this.recommendedBuild = 0,
    this.cardPaymentEnabled = true,
    this.noticeActive = false,
    this.noticeText = '',
    this.ordersRefreshSeconds = defaultOrdersRefreshSeconds,
  });

  /// Valores de la app cuando no hay configuración remota.
  static const RemoteSettings defaults = RemoteSettings();

  static const int defaultOrdersRefreshSeconds = 3;
  static const int minOrdersRefreshSeconds = 3;
  static const int maxOrdersRefreshSeconds = 30;

  /// Número de compilación mínimo de esta plataforma (0: sin mínimo).
  final int minimumBuild;

  /// Número de compilación recomendado de esta plataforma (0: ninguno).
  final int recommendedBuild;

  /// Si es falso, la app no ofrece pagar con tarjeta y remite a la caja.
  final bool cardPaymentEnabled;

  /// Aviso general sobre el menú.
  final bool noticeActive;
  final String noticeText;

  /// Intervalo de actualización de Mis pedidos (RF-27), ya acotado.
  final int ordersRefreshSeconds;

  /// El aviso del menú, si está activo y tiene texto.
  String? get notice {
    final text = noticeText.trim();
    return noticeActive && text.isNotEmpty ? text : null;
  }

  Duration get ordersRefreshInterval => Duration(seconds: ordersRefreshSeconds);

  /// Acota el intervalo de Mis pedidos entre 3 y 30 segundos.
  static int clampRefreshSeconds(int seconds) =>
      seconds.clamp(minOrdersRefreshSeconds, maxOrdersRefreshSeconds);

  /// Qué actualización necesita la compilación [installedBuild].
  UpdateRequirement updateFor(int installedBuild) {
    if (installedBuild < minimumBuild) return UpdateRequirement.required;
    if (installedBuild < recommendedBuild) {
      return UpdateRequirement.recommended;
    }
    return UpdateRequirement.none;
  }

  @override
  List<Object?> get props => [
    minimumBuild,
    recommendedBuild,
    cardPaymentEnabled,
    noticeActive,
    noticeText,
    ordersRefreshSeconds,
  ];
}

/// Resultado de comparar la versión instalada con la configuración remota.
enum UpdateRequirement { none, recommended, required }
