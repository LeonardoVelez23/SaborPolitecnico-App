import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/routes/staff_routes.dart';
import 'package:sabor_politecnico/app/shell/staff_push_listener.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/features/notifications/data/repositories/push_preferences_impl.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_registrar.dart';
import 'package:sabor_politecnico/features/staff/data/models/staff_models.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_order_card.dart';

import '../../helpers/push_fakes.dart';
import '../../helpers/staff_fixtures.dart';

const _delayedData = {
  'tipo': 'pedido_demorado',
  'pedido_id': '12',
  'sucursal_id': '3',
  'ruta': '/personal/pedidos',
};

SessionUser _user(String rol, {String? cargo, int? sucursalId = 3}) =>
    SessionUser(
      id: 1,
      rol: rol,
      nombre: 'Ana',
      cargo: cargo,
      sucursalId: sucursalId,
    );

class _MemoryStore implements KeyValueStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

void main() {
  group('quién recibe el aviso (RF-102)', () {
    test('admin de sucursal, cajero y empleado con sucursal', () {
      expect(receivesDelayAlerts(_user('admin', cargo: 'admin')), isTrue);
      expect(receivesDelayAlerts(_user('cajero')), isTrue);
      expect(receivesDelayAlerts(_user('empleado')), isTrue);
    });

    test('ni cocina, ni mesero, ni cliente', () {
      expect(receivesDelayAlerts(_user('cocinero')), isFalse);
      expect(receivesDelayAlerts(_user('mesero')), isFalse);
      expect(receivesDelayAlerts(_user('cliente')), isFalse);
      expect(receivesDelayAlerts(null), isFalse);
    });

    test('ni superadmin ni admin de restaurante, ni sin sucursal', () {
      expect(receivesDelayAlerts(_user('admin', cargo: 'superadmin')), isFalse);
      expect(
        receivesDelayAlerts(_user('admin', cargo: 'admin_restaurante')),
        isFalse,
      );
      expect(receivesDelayAlerts(_user('cajero', sucursalId: null)), isFalse);
    });
  });

  group('registro del token del personal', () {
    late FakePushMessaging messaging;
    late FakeDevicesRepository devices;
    late MemoryPushPreferences preferences;
    late PushRegistrar registrar;

    setUp(() {
      messaging = FakePushMessaging();
      devices = FakeDevicesRepository();
      preferences = MemoryPushPreferences();
      registrar = PushRegistrar(messaging, devices, preferences);
    });

    test('registra, renueva y borra al cerrar sesión', () async {
      await registrar.sessionStarted();
      expect(devices.registered, ['token-1']);

      messaging.refresh.add('token-2');
      await pumpEventQueue();
      expect(devices.registered, ['token-1', 'token-2']);

      await registrar.signOut();
      expect(devices.unregistered, ['token-2']);
      expect(messaging.deletedTokens, 1);
    });

    test('sin permiso o con el interruptor apagado no registra', () async {
      messaging.currentPermission = PushPermission.denied;
      await registrar.sessionStarted();
      expect(devices.registered, isEmpty);

      messaging.currentPermission = PushPermission.granted;
      preferences.enabled = false;
      await registrar.sessionStarted();
      expect(devices.registered, isEmpty);
    });

    test('el interruptor lo borra y lo vuelve a registrar', () async {
      await registrar.sessionStarted();
      await registrar.disable();
      expect(devices.unregistered, ['token-1']);
      messaging.currentToken = 'token-3';
      expect(await registrar.enable(), PushPermission.granted);
      expect(devices.registered.last, 'token-3');
    });

    test('el permiso se ofrece una sola vez', () async {
      messaging.currentPermission = PushPermission.notDetermined;
      expect(await registrar.shouldAsk(), isTrue);
      await registrar.declineAsk();
      expect(await registrar.shouldAsk(), isFalse);
    });

    test(
      'la preferencia del personal es independiente de la del cliente',
      () async {
        final store = _MemoryStore();
        final client = PushPreferencesImpl(store);
        final staff = PushPreferencesImpl.staff(store);
        await staff.saveEnabled(enabled: false);
        await staff.savePrompted();
        expect(await client.readEnabled(), isTrue);
        expect(await client.readPrompted(), isFalse);
        expect(await staff.readEnabled(), isFalse);
        expect(await staff.readPrompted(), isTrue);
      },
    );
  });

  group('aviso tocado', () {
    test(
      'pedido_demorado queda para el personal, no para el cliente',
      () async {
        final messaging = FakePushMessaging()
          ..initial = PushMessage.fromData(_delayedData);
        final push = PushNotifications(
          messaging,
          FakeDevicesRepository(),
          MemoryPushPreferences(),
        );
        await push.start();
        expect(push.hasPendingStaffAlert, isTrue);
        expect(push.pendingOrder, isNull);

        // Iniciar sesión como cliente descarta el aviso del personal.
        await push.clientSessionStarted();
        expect(push.hasPendingStaffAlert, isFalse);
      },
    );

    test('el aviso del cliente con estado solicitado abre su pedido', () async {
      final messaging = FakePushMessaging()
        ..initial = PushMessage.fromData({
          'tipo': 'pedido',
          'estado': 'solicitado',
          'pedido_id': '5',
          'ruta': '/pedidos/5',
        });
      final push = PushNotifications(
        messaging,
        FakeDevicesRepository(),
        MemoryPushPreferences(),
      );
      await push.start();
      expect(push.pendingOrder, 5);
      expect(push.hasPendingStaffAlert, isFalse);
    });
  });

  group('pantallas del personal', () {
    late FakePushMessaging messaging;
    late FakeDevicesRepository devices;
    late PushNotifications push;
    late PushRegistrar registrar;
    late MemoryPushPreferences staffPreferences;
    var reloads = 0;

    setUp(() {
      reloads = 0;
      messaging = FakePushMessaging();
      devices = FakeDevicesRepository();
      push = PushNotifications(messaging, devices, MemoryPushPreferences());
      staffPreferences = MemoryPushPreferences();
      registrar = PushRegistrar(messaging, devices, staffPreferences);
    });

    Future<void> pump(WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/inicio',
        routes: [
          GoRoute(
            path: '/inicio',
            builder: (context, state) => StaffPushListener(
              push: push,
              registrar: registrar,
              onMessage: () => reloads++,
              child: const Scaffold(body: Text('inicio')),
            ),
          ),
          GoRoute(
            path: AppRoutes.staffTab(StaffTab.pedidos),
            builder: (context, state) => const Scaffold(body: Text('pedidos')),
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
    }

    testWidgets('registra el token y no pide permiso si ya está', (
      tester,
    ) async {
      await pump(tester);
      expect(devices.registered, ['token-1']);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('explica y pide el permiso una sola vez', (tester) async {
      messaging
        ..currentPermission = PushPermission.notDetermined
        ..requestResult = PushPermission.granted;
      await pump(tester);
      expect(find.byKey(const Key('push_ask_accept')), findsOneWidget);
      expect(find.text('¿Te avisamos de pedidos demorados?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('push_ask_decline')));
      await tester.pumpAndSettle();
      expect(staffPreferences.prompted, isTrue);
      expect(messaging.permissionRequests, 0);

      await pump(tester);
      expect(find.byKey(const Key('push_ask_accept')), findsNothing);
    });

    testWidgets('al tocar el aviso abre Pedidos del personal', (tester) async {
      await push.start();
      await pump(tester);
      messaging.opened.add(PushMessage.fromData(_delayedData));
      await tester.pumpAndSettle();
      expect(find.text('pedidos'), findsOneWidget);
      expect(push.hasPendingStaffAlert, isFalse);
    });

    testWidgets('el aviso que abrió la app con sesión nueva abre Pedidos', (
      tester,
    ) async {
      messaging.initial = PushMessage.fromData(_delayedData);
      await push.start();
      await pump(tester);
      expect(find.text('pedidos'), findsOneWidget);
    });

    testWidgets('con la app abierta muestra el aviso, recarga y lleva a Ver', (
      tester,
    ) async {
      await pump(tester);
      messaging.foreground.add(
        PushMessage.fromData(
          _delayedData,
          body: 'Pedido #12 lleva 10 min sin confirmar',
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Pedido #12 lleva 10 min sin confirmar'),
        findsOneWidget,
      );
      expect(reloads, 1);

      await tester.tap(find.text('Ver'));
      await tester.pumpAndSettle();
      expect(find.text('pedidos'), findsOneWidget);
    });

    testWidgets('los avisos del cliente no los atiende', (tester) async {
      await pump(tester);
      messaging.foreground.add(
        PushMessage.fromData({
          'tipo': 'pedido',
          'estado': 'solicitado',
          'pedido_id': '5',
        }, body: 'Tu pedido #5 sigue en espera. Ya avisamos al local.'),
      );
      await tester.pump();
      expect(reloads, 0);
      expect(find.textContaining('sigue en espera'), findsNothing);
    });
  });

  group('etiqueta «Demorado»', () {
    Map<String, dynamic> json(String estado, {Object? aviso}) => {
      'id': 7,
      'fecha': '2026-11-24',
      'hora': '12:00:00',
      'modalidad': 'en línea',
      'estado': estado,
      'valor_total': '5.00',
      'aviso_demora_en': ?aviso,
      'detalles': const [],
    };

    test('el modelo lee aviso_demora_en (o null)', () {
      final order = StaffOrderModel.fromJson(
        json('solicitado', aviso: '2026-11-24T17:10:00.000Z'),
      );
      expect(order.avisoDemoraEn, DateTime.utc(2026, 11, 24, 17, 10).toLocal());
      expect(order.hasDelayNotice, isTrue);
      expect(
        StaffOrderModel.fromJson(json('solicitado')).hasDelayNotice,
        isFalse,
      );
    });

    test('solo cuenta mientras sigue solicitado', () {
      final confirmed = StaffOrderModel.fromJson(
        json('confirmado', aviso: '2026-11-24T17:10:00.000Z'),
      );
      expect(confirmed.hasDelayNotice, isFalse);
    });

    Future<void> pumpCard(WidgetTester tester, StaffOrder order) =>
        tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: StaffOrderCard(
                  order: order,
                  role: StaffRole.cajero,
                  now: staffBase,
                  onAdvance: (_) {},
                ),
              ),
            ),
          ),
        );

    testWidgets('se ve con texto y semántica en un pedido avisado', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final order = StaffOrderModel.fromJson(
        json('solicitado', aviso: '2026-11-24T17:10:00.000Z'),
      );
      await pumpCard(tester, order);
      expect(find.byKey(const Key('staff_delay_7')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('staff_delay_7')),
          matching: find.text('Sin confirmar'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.byKey(const Key('staff_delay_7'))).label,
        contains('Pedido demorado: aún sin confirmar'),
      );
      handle.dispose();
    });

    testWidgets('no aparece sin aviso', (tester) async {
      await pumpCard(tester, staffOrder(id: 7));
      expect(find.byKey(const Key('staff_delay_7')), findsNothing);
    });
  });
}
