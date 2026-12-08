import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sabor_politecnico/core/alerts/new_order_alert.dart';
import 'package:sabor_politecnico/l10n/app_localizations.dart';

/// [NewOrderAlert] con notificaciones locales: canal Android «Pedidos nuevos»
/// (importancia alta, sonido y vibración). Solo lo crea `main`.
class LocalNewOrderAlert implements NewOrderAlert {
  LocalNewOrderAlert({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// Canal de Android de los pedidos nuevos del local.
  static const String channelId = 'pedidos_nuevos';

  static const int _notificationId = 7001;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// Crea el canal con el nombre en el idioma del teléfono.
  Future<void> init() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final l10n = _systemLocalizations();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              channelId,
              l10n.newOrderChannelName,
              description: l10n.newOrderChannelDescription,
              importance: Importance.high,
              playSound: true,
              enableVibration: true,
              vibrationPattern: Int64List.fromList([0, 400, 200, 400]),
            ),
          );
      _ready = true;
    } on Object catch (error) {
      debugPrint('Pedidos nuevos: $error');
    }
  }

  static AppLocalizations _systemLocalizations() {
    final language = PlatformDispatcher.instance.locale.languageCode;
    return lookupAppLocalizations(Locale(language == 'en' ? 'en' : 'es'));
  }

  @override
  Future<void> ensurePermission() async {
    if (!_ready) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } on Object catch (error) {
      debugPrint('Pedidos nuevos: $error');
    }
  }

  @override
  Future<void> notify(int count) async {
    if (!_ready || count <= 0) return;
    try {
      final l10n = _systemLocalizations();
      await _plugin.show(
        id: _notificationId,
        title: l10n.newOrderNotificationTitle(count),
        body: l10n.newOrderNotificationBody,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            l10n.newOrderChannelName,
            channelDescription: l10n.newOrderChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            icon: 'ic_notification',
          ),
        ),
      );
    } on Object catch (error) {
      debugPrint('Pedidos nuevos: $error');
    }
  }
}
