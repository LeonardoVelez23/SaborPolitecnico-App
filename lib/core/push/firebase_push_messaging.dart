import 'dart:async';
import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/l10n/app_localizations.dart';

/// [PushMessaging] con Firebase Cloud Messaging. Solo lo crea `main`.
///
/// Con la app en segundo plano o cerrada, Android muestra el aviso solo
/// (canal `pedidos`, ícono y color del manifiesto). Con la app abierta,
/// FCM no lo muestra: la app avisa dentro de ella ([onForegroundMessage]).
///
/// Se usan `getToken`, `onTokenRefresh` y `deleteToken` (marcados obsoletos
/// en firebase_messaging 17 a favor de `register`/`onRegistered`) porque
/// devuelven el token directamente y siguen funcionando igual.
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging({FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  /// Canal de Android de los avisos del pedido (el backend lo usa).
  static const String channelId = 'pedidos';

  final FirebaseMessaging _messaging;

  /// Crea el canal `pedidos` (importancia alta) con el nombre en el idioma
  /// del teléfono. Si falla, FCM usa su canal por defecto.
  Future<void> init() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final l10n = _systemLocalizations();
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
      );
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              channelId,
              l10n.pushChannelName,
              description: l10n.pushChannelDescription,
              importance: Importance.high,
            ),
          );
    } on Object catch (error) {
      debugPrint('Notificaciones: $error');
    }
  }

  static AppLocalizations _systemLocalizations() {
    final language = PlatformDispatcher.instance.locale.languageCode;
    return lookupAppLocalizations(Locale(language == 'en' ? 'en' : 'es'));
  }

  @override
  String get platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  @override
  Future<PushPermission> permission() async =>
      _map((await _messaging.getNotificationSettings()).authorizationStatus);

  @override
  Future<PushPermission> requestPermission() async =>
      _map((await _messaging.requestPermission()).authorizationStatus);

  PushPermission _map(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
  };

  @override
  Future<String?> token() async {
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on Object catch (error) {
      debugPrint('Notificaciones: $error');
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Future<void> deleteToken() async {
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } on Object catch (error) {
      debugPrint('Notificaciones: $error');
    }
  }

  @override
  Stream<PushMessage> get onForegroundMessage =>
      FirebaseMessaging.onMessage.map(_toMessage);

  @override
  Stream<PushMessage> get onMessageOpened =>
      FirebaseMessaging.onMessageOpenedApp.map(_toMessage);

  @override
  Future<PushMessage?> initialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _toMessage(message);
  }

  PushMessage _toMessage(RemoteMessage message) => PushMessage.fromData(
    message.data,
    title: message.notification?.title,
    body: message.notification?.body,
  );

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
    } on Object catch (error) {
      debugPrint('Notificaciones (topic $topic): $error');
    }
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
    } on Object catch (error) {
      debugPrint('Notificaciones (topic $topic): $error');
    }
  }
}
