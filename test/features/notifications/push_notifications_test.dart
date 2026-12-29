import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/data/datasources/devices_remote_datasource.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/presentation/viewmodels/notifications_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/notifications_switch.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/push_notifications_listener.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/push_fakes.dart';
import '../../helpers/stub_adapter.dart';

void main() {
  late FakePushMessaging messaging;
  late FakeDevicesRepository devices;
  late MemoryPushPreferences preferences;
  late PushNotifications push;

  setUp(() {
    messaging = FakePushMessaging();
    devices = FakeDevicesRepository();
    preferences = MemoryPushPreferences();
    push = PushNotifications(messaging, devices, preferences);
  });

  group('registro del dispositivo (RF-47)', () {
    test('con sesión de cliente y permiso, registra el token', () async {
      await push.clientSessionStarted();
      expect(devices.registered, ['token-1']);
    });

    test('sin permiso del sistema no registra ni pide el permiso', () async {
      messaging.currentPermission = PushPermission.denied;
      await push.clientSessionStarted();
      expect(devices.registered, isEmpty);
      expect(messaging.permissionRequests, 0);
    });

    test('con los avisos desactivados no registra', () async {
      preferences.enabled = false;
      await push.clientSessionStarted();
      expect(devices.registered, isEmpty);
    });

    test('sin sesión de cliente (personal) no registra nada', () async {
      await push.start();
      expect(devices.registered, isEmpty);
    });

    test('el token renovado se registra mientras hay sesión', () async {
      await push.clientSessionStarted();
      messaging.refresh.add('token-2');
      await pumpEventQueue();
      expect(devices.registered, ['token-1', 'token-2']);

      push.clientSessionEnded();
      messaging.refresh.add('token-3');
      await pumpEventQueue();
      expect(devices.registered, ['token-1', 'token-2']);
    });

    test(
      'al cerrar sesión borra el token del servidor y del teléfono',
      () async {
        await push.clientSessionStarted();
        await push.signOut();
        expect(devices.unregistered, ['token-1']);
        expect(messaging.deletedTokens, 1);
      },
    );

    test('al eliminar la cuenta solo invalida el token local', () async {
      await push.clientSessionStarted();
      await push.accountDeleted();
      expect(devices.unregistered, isEmpty);
      expect(messaging.deletedTokens, 1);
    });

    test('desactivar borra el token; activar lo vuelve a registrar', () async {
      await push.clientSessionStarted();
      await push.disable();
      expect(preferences.enabled, isFalse);
      expect(devices.unregistered, ['token-1']);

      messaging.currentToken = 'token-nuevo';
      expect(await push.enable(), PushPermission.granted);
      expect(preferences.enabled, isTrue);
      expect(devices.registered.last, 'token-nuevo');
    });
  });

  group('pedir el permiso', () {
    test('se ofrece una sola vez y, si acepta, registra', () async {
      messaging
        ..currentPermission = PushPermission.notDetermined
        ..requestResult = PushPermission.granted;
      await push.clientSessionStarted();
      expect(devices.registered, isEmpty);

      expect(await push.shouldAsk(), isTrue);
      expect(await push.ask(), isTrue);
      expect(devices.registered, ['token-1']);
      expect(await push.shouldAsk(), isFalse);
    });

    test('"Ahora no" no vuelve a preguntar', () async {
      messaging.currentPermission = PushPermission.notDetermined;
      await push.declineAsk();
      expect(await push.shouldAsk(), isFalse);
      expect(messaging.permissionRequests, 0);
    });

    test('con el permiso ya concedido no pregunta', () async {
      expect(await push.shouldAsk(), isFalse);
    });
  });

  group('avisos tocados', () {
    test('el aviso que abrió la app queda pendiente', () async {
      messaging.initial = PushMessage.fromData({'pedido_id': '41'});
      await push.start();
      expect(push.pendingOrder, 41);
      push.orderOpened();
      expect(push.pendingOrder, isNull);
    });

    test('lee pedido_id del data del backend', () {
      final message = PushMessage.fromData({
        'tipo': 'pedido',
        'pedido_id': '7',
        'estado': 'listo',
        'ruta': '/pedidos/7',
      }, title: 'SaborHub');
      expect(message.orderId, 7);
      expect(message.title, 'SaborHub');
      expect(PushMessage.fromData({}).orderId, isNull);
    });
  });

  test('PUT y DELETE /dispositivos envían el token y la plataforma', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': {}});
    final remote = DevicesRemoteDataSourceImpl(apiClientWith(adapter));

    await remote.register(token: 'abc', platform: 'android');
    expect(adapter.lastRequest?.method, 'PUT');
    expect(adapter.lastRequest?.path, 'dispositivos');
    expect(adapter.lastRequest?.data, {
      'token': 'abc',
      'plataforma': 'android',
    });

    await remote.unregister('abc');
    expect(adapter.lastRequest?.method, 'DELETE');
    expect(adapter.lastRequest?.data, {'token': 'abc'});
  });

  group('pantallas del cliente', () {
    Future<GoRouter> pumpShell(
      WidgetTester tester, {
      VoidCallback? onMessage,
    }) async {
      final router = GoRouter(
        initialLocation: '/menu',
        routes: [
          GoRoute(
            path: '/menu',
            builder: (context, state) => PushNotificationsListener(
              push: push,
              onMessage: onMessage,
              child: const Scaffold(body: Text('menu')),
            ),
          ),
          GoRoute(
            path: '/pedidos/:id',
            builder: (context, state) =>
                Scaffold(body: Text('pedido ${state.pathParameters['id']}')),
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('al tocar un aviso abre el detalle del pedido', (tester) async {
      await push.start();
      await pumpShell(tester);
      expect(devices.registered, ['token-1']);

      messaging.opened.add(PushMessage.fromData({'pedido_id': '41'}));
      await tester.pumpAndSettle();

      expect(find.text('pedido 41'), findsOneWidget);
      expect(push.pendingOrder, isNull);
    });

    testWidgets('el aviso tocado con la app cerrada se abre tras el login', (
      tester,
    ) async {
      messaging.initial = PushMessage.fromData({'pedido_id': '9'});
      await push.start();

      await pumpShell(tester);
      expect(find.text('pedido 9'), findsOneWidget);
    });

    testWidgets('con la app abierta muestra el aviso y recarga los pedidos', (
      tester,
    ) async {
      var reloads = 0;
      await pumpShell(tester, onMessage: () => reloads++);

      messaging.foreground.add(
        PushMessage.fromData({
          'pedido_id': '5',
        }, body: 'Tu pedido #5 está listo'),
      );
      await tester.pumpAndSettle();

      expect(reloads, 1);
      expect(find.text('Tu pedido #5 está listo'), findsOneWidget);

      await tester.tap(find.text('Ver'));
      await tester.pumpAndSettle();
      expect(find.text('pedido 5'), findsOneWidget);
    });

    testWidgets(
      'push de en camino (texto del servidor): tocarlo abre el pedido',
      (tester) async {
        await push.start();
        await pumpShell(tester);

        messaging.opened.add(
          PushMessage.fromData({
            'tipo': 'pedido',
            'pedido_id': '42',
            'estado': 'en camino',
            'ruta': '/pedidos/42',
          }, body: 'Tu pedido #42 va en camino'),
        );
        await tester.pumpAndSettle();

        expect(find.text('pedido 42'), findsOneWidget);
        expect(push.pendingOrder, isNull);
      },
    );

    testWidgets(
      'push de en camino con la app abierta muestra el texto del servidor y Ver abre el pedido',
      (tester) async {
        var reloads = 0;
        await pumpShell(tester, onMessage: () => reloads++);

        messaging.foreground.add(
          PushMessage.fromData({
            'tipo': 'pedido',
            'pedido_id': '42',
            'estado': 'en camino',
            'ruta': '/pedidos/42',
          }, body: 'Tu pedido #42 va en camino'),
        );
        await tester.pumpAndSettle();

        expect(reloads, 1);
        expect(find.text('Tu pedido #42 va en camino'), findsOneWidget);

        await tester.tap(find.text('Ver'));
        await tester.pumpAndSettle();
        expect(find.text('pedido 42'), findsOneWidget);
      },
    );

    testWidgets('tras el primer pedido explica y pide el permiso una vez', (
      tester,
    ) async {
      messaging
        ..currentPermission = PushPermission.notDetermined
        ..requestResult = PushPermission.granted;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    unawaited(maybeAskForPushPermission(context, push)),
                child: const Text('pedido enviado'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('pedido enviado'));
      await tester.pumpAndSettle();
      expect(find.text('¿Te avisamos cuando esté listo?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('push_ask_accept')));
      await tester.pumpAndSettle();
      expect(messaging.permissionRequests, 1);

      await tester.tap(find.text('pedido enviado'));
      await tester.pumpAndSettle();
      expect(find.text('¿Te avisamos cuando esté listo?'), findsNothing);
    });
  });

  group('interruptor de Perfil', () {
    late FakeAppSettingsOpener settingsOpener;

    setUp(() => settingsOpener = FakeAppSettingsOpener());

    Future<NotificationsSettingsViewModel> pumpSwitch(
      WidgetTester tester,
    ) async {
      final viewModel = NotificationsSettingsViewModel(push, settingsOpener);
      await viewModel.load();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: Scaffold(
            body: BlocProvider.value(
              value: viewModel,
              child: const NotificationsSwitch(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return viewModel;
    }

    SwitchListTile tile(WidgetTester tester) => tester.widget<SwitchListTile>(
      find.byKey(const Key('notifications_switch')),
    );

    testWidgets('apagarlo borra el token y lo deja apagado', (tester) async {
      await push.clientSessionStarted();
      final viewModel = await pumpSwitch(tester);
      expect(tile(tester).value, isTrue);

      await tester.tap(find.byKey(const Key('notifications_switch')));
      await tester.pumpAndSettle();

      expect(tile(tester).value, isFalse);
      expect(preferences.enabled, isFalse);
      expect(devices.unregistered, ['token-1']);
      await viewModel.close();
    });

    testWidgets('bloqueado por el sistema: lo dice y abre los ajustes', (
      tester,
    ) async {
      messaging
        ..currentPermission = PushPermission.denied
        ..requestResult = PushPermission.denied;
      final viewModel = await pumpSwitch(tester);

      expect(tile(tester).value, isFalse);
      expect(
        find.textContaining('bloqueados en los ajustes del teléfono'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('notifications_switch')));
      await tester.pumpAndSettle();
      expect(settingsOpener.opened, 1);
      await viewModel.close();
    });

    testWidgets('encenderlo pide el permiso y registra', (tester) async {
      preferences.enabled = false;
      messaging.currentPermission = PushPermission.notDetermined;
      await push.clientSessionStarted();
      final viewModel = await pumpSwitch(tester);
      expect(tile(tester).value, isFalse);

      await tester.tap(find.byKey(const Key('notifications_switch')));
      await tester.pumpAndSettle();

      expect(tile(tester).value, isTrue);
      expect(messaging.permissionRequests, 1);
      expect(devices.registered, ['token-1']);
      await viewModel.close();
    });
  });
}
