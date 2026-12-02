import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/session/jwt_expiry.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

import '../../helpers/fake_session_controller.dart';
import '../../helpers/fake_token_storage.dart';

class _BrokenTokenStorage implements TokenStorage {
  @override
  Future<String?> read() => throw Exception('almacenamiento corrupto');

  @override
  Future<void> save(String token) async {}

  @override
  Future<void> clear() async {}

  @override
  Future<DateTime?> readLastActive() async => null;

  @override
  Future<void> saveLastActive(DateTime time) async {}
}

/// JWT sin firma válida (la app no la verifica) que vence en [exp].
String jwtWithExp(DateTime exp) {
  String part(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final seconds = exp.millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256'})}.${part({'id': 1, 'exp': seconds})}.firma';
}

void main() {
  test('empieza en unknown', () {
    expect(
      createTestSessionCubit(FakeTokenStorage()).state,
      SessionStatus.unknown,
    );
  });

  blocTest<SessionCubit, SessionStatus>(
    'restore sin token emite unauthenticated',
    build: () => createTestSessionCubit(FakeTokenStorage()),
    act: (cubit) => cubit.restore(),
    expect: () => [SessionStatus.unauthenticated],
  );

  final previous = FakeTokenStorage('jwt');
  blocTest<SessionCubit, SessionStatus>(
    'al abrir la app pide iniciar sesión aunque haya un token guardado',
    build: () => createTestSessionCubit(previous),
    act: (cubit) => cubit.restore(),
    expect: () => [SessionStatus.unauthenticated],
    verify: (_) => expect(previous.token, isNull),
  );

  group('restore tras un cierre de Android en segundo plano', () {
    final now = DateTime.utc(2026, 12, 1, 12);
    String token({
      String rol = 'cliente',
      Duration vence = const Duration(minutes: 10),
    }) {
      String part(Map<String, Object> json) =>
          base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
      final exp = now.add(vence).millisecondsSinceEpoch ~/ 1000;
      return '${part({'alg': 'HS256'})}.'
          '${part({'id': 7, 'rol': rol, 'nombres': 'Diego', 'exp': exp})}.firma';
    }

    SessionCubit build(FakeTokenStorage storage) =>
        createTestSessionCubit(storage, now: () => now);

    test(
      'recupera la sesión del cliente con token vigente y uso reciente',
      () async {
        final storage = FakeTokenStorage(token())
          ..lastActive = now.subtract(const Duration(minutes: 3));
        final cubit = build(storage);
        await cubit.restore();
        expect(cubit.state, SessionStatus.authenticated);
        expect(
          cubit.user,
          const SessionUser(id: 7, rol: 'cliente', nombre: 'Diego'),
        );
        expect(storage.token, isNotNull);
        await cubit.close();
      },
    );

    test('pide iniciar sesión si pasó el tiempo de inactividad', () async {
      final storage = FakeTokenStorage(token())
        ..lastActive = now.subtract(const Duration(minutes: 11));
      final cubit = build(storage);
      await cubit.restore();
      expect(cubit.state, SessionStatus.unauthenticated);
      expect(storage.token, isNull);
      await cubit.close();
    });

    test('pide iniciar sesión si el token venció', () async {
      final storage = FakeTokenStorage(
        token(vence: const Duration(minutes: -1)),
      )..lastActive = now.subtract(const Duration(minutes: 1));
      final cubit = build(storage);
      await cubit.restore();
      expect(cubit.state, SessionStatus.unauthenticated);
      await cubit.close();
    });

    test('el personal siempre vuelve a iniciar sesión', () async {
      final storage = FakeTokenStorage(token(rol: 'cajero'))
        ..lastActive = now.subtract(const Duration(minutes: 1));
      final cubit = build(storage);
      await cubit.restore();
      expect(cubit.state, SessionStatus.unauthenticated);
      await cubit.close();
    });

    test('sin registro del último uso pide iniciar sesión', () async {
      final cubit = build(FakeTokenStorage(token()));
      await cubit.restore();
      expect(cubit.state, SessionStatus.unauthenticated);
      await cubit.close();
    });
  });

  blocTest<SessionCubit, SessionStatus>(
    'restore con almacenamiento roto emite unauthenticated',
    build: () => createTestSessionCubit(_BrokenTokenStorage()),
    act: (cubit) => cubit.restore(),
    expect: () => [SessionStatus.unauthenticated],
  );

  final storage = FakeTokenStorage();
  blocTest<SessionCubit, SessionStatus>(
    'start guarda el token y end lo borra',
    build: () => createTestSessionCubit(storage),
    act: (cubit) async {
      await cubit.start('jwt');
      expect(storage.token, 'jwt');
      await cubit.end();
    },
    expect: () => [SessionStatus.authenticated, SessionStatus.unauthenticated],
    verify: (_) => expect(storage.token, isNull),
  );

  group('vencimiento (20 min desde el login) e inactividad', () {
    final loginAt = DateTime.utc(2026, 11, 16, 12);
    late DateTime now;
    late FakeTokenStorage storage;

    SessionCubit build() => createTestSessionCubit(
      storage,
      inactivityTimeout: const Duration(minutes: 5),
      now: () => now,
    );

    setUp(() {
      now = loginAt;
      storage = FakeTokenStorage();
    });

    test('lee el vencimiento del token', () {
      final exp = loginAt.add(const Duration(minutes: 20));
      expect(jwtExpiry(jwtWithExp(exp)), exp);
      expect(jwtExpiry('no-es-un-jwt'), isNull);
      expect(jwtExpiry('a.b.c'), isNull);
    });

    testWidgets('a los 20 minutos la sesión vence aunque se use la app', (
      tester,
    ) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.start(jwtWithExp(loginAt.add(const Duration(minutes: 20))));

      for (var minute = 1; minute < 20; minute++) {
        await tester.pump(const Duration(minutes: 1));
        cubit.userActivity();
      }
      expect(cubit.state, SessionStatus.authenticated);

      await tester.pump(const Duration(minutes: 1));
      expect(cubit.state, SessionStatus.expired);
      expect(storage.token, isNull);
    });

    testWidgets('tras 5 minutos sin tocar la pantalla la sesión vence', (
      tester,
    ) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.start(jwtWithExp(loginAt.add(const Duration(minutes: 20))));

      await tester.pump(const Duration(minutes: 4));
      cubit.userActivity();
      await tester.pump(const Duration(minutes: 4));
      expect(cubit.state, SessionStatus.authenticated);

      await tester.pump(const Duration(minutes: 1));
      expect(cubit.state, SessionStatus.expired);
    });

    testWidgets('el personal tiene 15 minutos sin uso (RN-41)', (tester) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.start(
        jwtWithExp(loginAt.add(const Duration(hours: 8))),
        user: const SessionUser(id: 3, rol: 'mesero', nombre: 'Sofía Ramírez'),
      );
      expect(cubit.user?.isStaff, isTrue);

      await tester.pump(const Duration(minutes: 14));
      expect(cubit.state, SessionStatus.authenticated);

      await tester.pump(const Duration(minutes: 1));
      expect(cubit.state, SessionStatus.expired);
      expect(cubit.user, isNull);
    });

    testWidgets('al volver de segundo plano revisa el tiempo sin uso', (
      tester,
    ) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.start(jwtWithExp(loginAt.add(const Duration(minutes: 20))));

      await cubit.appPaused();
      now = loginAt.add(const Duration(minutes: 2));
      await cubit.appResumed();
      expect(cubit.state, SessionStatus.authenticated);

      await cubit.appPaused();
      now = now.add(const Duration(minutes: 6));
      await cubit.appResumed();
      expect(cubit.state, SessionStatus.expired);
    });
  });
}
