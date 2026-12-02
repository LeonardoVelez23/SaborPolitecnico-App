import 'dart:async';

import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/platform/app_settings_opener.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/devices_repository.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/push_preferences.dart';

/// FCM simulado: el test decide el permiso, el token y los avisos.
class FakePushMessaging implements PushMessaging {
  FakePushMessaging({
    this.currentPermission = PushPermission.granted,
    this.requestResult = PushPermission.granted,
    this.currentToken = 'token-1',
    this.initial,
  });

  PushPermission currentPermission;
  PushPermission requestResult;
  String? currentToken;
  PushMessage? initial;
  int permissionRequests = 0;
  int deletedTokens = 0;
  final subscribedTopics = <String>[];
  final unsubscribedTopics = <String>[];
  final activeTopics = <String>{};

  final refresh = StreamController<String>.broadcast();
  final foreground = StreamController<PushMessage>.broadcast();
  final opened = StreamController<PushMessage>.broadcast();

  @override
  String get platform => 'android';

  @override
  Future<PushPermission> permission() async => currentPermission;

  @override
  Future<PushPermission> requestPermission() async {
    permissionRequests++;
    return currentPermission = requestResult;
  }

  @override
  Future<String?> token() async => currentToken;

  @override
  Stream<String> get onTokenRefresh => refresh.stream;

  @override
  Future<void> deleteToken() async {
    deletedTokens++;
    currentToken = null;
  }

  @override
  Stream<PushMessage> get onForegroundMessage => foreground.stream;

  @override
  Stream<PushMessage> get onMessageOpened => opened.stream;

  @override
  Future<PushMessage?> initialMessage() async => initial;

  @override
  Future<void> subscribeToTopic(String topic) async {
    subscribedTopics.add(topic);
    activeTopics.add(topic);
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    unsubscribedTopics.add(topic);
    activeTopics.remove(topic);
  }
}

/// Servidor simulado de `/dispositivos`.
class FakeDevicesRepository implements DevicesRepository {
  final registered = <String>[];
  final unregistered = <String>[];
  bool fail = false;

  @override
  Future<Result<void>> register({
    required String token,
    required String platform,
  }) async {
    if (fail) return const Failed(ServerFailure('error'));
    registered.add(token);
    return const Success(null);
  }

  @override
  Future<Result<void>> unregister(String token) async {
    unregistered.add(token);
    return const Success(null);
  }
}

class MemoryPushPreferences implements PushPreferences {
  MemoryPushPreferences({this.enabled = true, this.prompted = false});

  bool enabled;
  bool prompted;

  @override
  Future<bool> readEnabled() async => enabled;

  @override
  Future<void> saveEnabled({required bool enabled}) async =>
      this.enabled = enabled;

  @override
  Future<bool> readPrompted() async => prompted;

  @override
  Future<void> savePrompted() async => prompted = true;
}

class FakeAppSettingsOpener implements AppSettingsOpener {
  int opened = 0;

  @override
  Future<void> openAppSettings() async => opened++;
}
