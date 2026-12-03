import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/restaurant_status_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/data/repositories/restaurant_status_repository_impl.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/restaurant_status_repository.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_restaurant_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_state.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/restaurant_suspended_banner.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

const _suspended = {
  'id': 3,
  'nombre': 'Sabor',
  'estado': 'suspendido',
  'motivo_suspension': ' Falta el pago de diciembre ',
  'suspendido_en': '2026-12-02T10:00:00.000Z',
};

class _Remote implements RestaurantStatusRemoteDataSource {
  _Remote(this.error);
  final AppException error;
  @override
  Future<RestaurantStatus> getStatus() async => throw error;
}

class _Repo implements RestaurantStatusRepository {
  Result<RestaurantStatus?> result = const Success(null);
  int calls = 0;
  @override
  Future<Result<RestaurantStatus?>> getStatus() async {
    calls++;
    return result;
  }
}

class _Vm extends MockCubit<RestaurantStatusState>
    implements RestaurantStatusViewModel {
  _Vm(RestaurantStatusState state) {
    whenListen(
      this,
      const Stream<RestaurantStatusState>.empty(),
      initialState: state,
    );
  }
}

Widget _app(
  RestaurantStatusState state, {
  double scale = 1,
  bool showMembership = false,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: BlocProvider<RestaurantStatusViewModel>.value(
    value: _Vm(state),
    child: Scaffold(
      body: RestaurantSuspendedGate(
        showMembership: showMembership,
        child: const Text('contenido'),
      ),
    ),
  ),
);

void main() {
  group('datos', () {
    test('lee un restaurante suspendido con motivo y fecha', () async {
      final repo = RestaurantStatusRepositoryImpl(
        RestaurantStatusRemoteDataSourceImpl(
          apiClientWith(
            StubAdapter(body: {'success': true, 'data': _suspended}),
          ),
        ),
      );
      final result = await repo.getStatus();
      final status = (result as Success<RestaurantStatus?>).value!;
      expect(status.suspendido, isTrue);
      expect(status.motivo, 'Falta el pago de diciembre');
      expect(status.suspendidoEn, isNotNull);
    });

    test('activo: sin motivo ni fecha', () async {
      final repo = RestaurantStatusRepositoryImpl(
        RestaurantStatusRemoteDataSourceImpl(
          apiClientWith(
            StubAdapter(
              body: {
                'success': true,
                'data': {
                  'id': 3,
                  'nombre': 'Sabor',
                  'estado': 'activo',
                  'motivo_suspension': null,
                  'suspendido_en': null,
                },
              },
            ),
          ),
        ),
      );
      final status =
          ((await repo.getStatus()) as Success<RestaurantStatus?>).value!;
      expect(status.suspendido, isFalse);
      expect(status.motivo, isNull);
    });

    for (final code in [403, 404]) {
      test('$code no es error: sin aviso', () async {
        final repo = RestaurantStatusRepositoryImpl(
          RestaurantStatusRemoteDataSourceImpl(
            apiClientWith(
              StubAdapter(
                statusCode: code,
                body: {'success': false, 'message': 'no'},
              ),
            ),
          ),
        );
        final result = await repo.getStatus();
        expect(result, isA<Success<RestaurantStatus?>>());
        expect((result as Success<RestaurantStatus?>).value, isNull);
      });
    }

    test('lee el estado de la membresía', () async {
      Future<RestaurantStatus> read(Map<String, Object?> extra) async {
        final repo = RestaurantStatusRepositoryImpl(
          RestaurantStatusRemoteDataSourceImpl(
            apiClientWith(
              StubAdapter(
                body: {
                  'success': true,
                  'data': {
                    'id': 3,
                    'nombre': 'Sabor',
                    'estado': 'activo',
                    ...extra,
                  },
                },
              ),
            ),
          ),
        );
        return ((await repo.getStatus()) as Success<RestaurantStatus?>).value!;
      }

      final expiring = await read({
        'membresia_estado': 'por_vencer',
        'membresia_vence_en': '2026-12-09',
        'membresia_dias_restantes': 6,
      });
      expect(expiring.membershipNotice, MembershipNotice.expiring);
      expect(expiring.membershipEndsOn, DateTime(2026, 12, 9));
      expect(
        (await read({'membresia_estado': 'vencida'})).membershipNotice,
        MembershipNotice.expired,
      );
      expect(
        (await read({'membresia_estado': 'al_dia'})).membershipNotice,
        MembershipNotice.none,
      );
      expect((await read({})).membershipNotice, MembershipNotice.none);
    });

    test('otros errores llegan como fallo', () async {
      final repo = RestaurantStatusRepositoryImpl(
        _Remote(
          const ServerException.of(MessageCode.unexpected, statusCode: 500),
        ),
      );
      expect(await repo.getStatus(), isA<Failed<RestaurantStatus?>>());
      final net = RestaurantStatusRepositoryImpl(
        _Remote(const NetworkException()),
      );
      expect(await net.getStatus(), isA<Failed<RestaurantStatus?>>());
    });
  });

  group('viewmodel', () {
    late _Repo repo;
    setUp(() => repo = _Repo());

    RestaurantStatusViewModel vm() => RestaurantStatusViewModel(
      GetRestaurantStatusUseCase(repo),
      refreshInterval: Duration.zero,
    );

    test('al entrar consulta y expone la suspensión', () async {
      repo.result = const Success(
        RestaurantStatus(id: 1, nombre: 'S', suspendido: true, motivo: 'x'),
      );
      final v = vm()..start();
      await Future<void>.delayed(Duration.zero);
      expect(v.state.suspended, isTrue);
      expect(repo.calls, 1);
      await v.close();
    });

    test('sin aviso si no aplica y conserva lo último ante un fallo', () async {
      final v = vm();
      await v.load();
      expect(v.state.suspended, isFalse);
      repo.result = const Success(
        RestaurantStatus(id: 1, nombre: 'S', suspendido: true),
      );
      await v.load();
      repo.result = const Failed(NetworkFailure('', code: MessageCode.network));
      await v.load();
      expect(v.state.suspended, isTrue);
      repo.result = const Success(
        RestaurantStatus(id: 1, nombre: 'S', suspendido: false),
      );
      await v.load();
      expect(v.state.suspended, isFalse);
      await v.close();
    });

    test('volver a primer plano vuelve a consultar; pausar no', () async {
      final v = vm()..start();
      await Future<void>.delayed(Duration.zero);
      v.pause();
      expect(repo.calls, 1);
      v.resume();
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls, 2);
      await v.close();
    });
  });

  group('banner', () {
    const withReason = RestaurantStatus(
      id: 1,
      nombre: 'S',
      suspendido: true,
      motivo: 'Falta el pago de diciembre',
    );

    testWidgets('con motivo y fecha', (tester) async {
      await tester.pumpWidget(
        _app(
          RestaurantStatusState(
            status: RestaurantStatus(
              id: 1,
              nombre: 'S',
              suspendido: true,
              motivo: withReason.motivo,
              suspendidoEn: DateTime(2026, 12, 2),
            ),
          ),
        ),
      );
      expect(
        find.text(
          'Tu restaurante está suspendido. Los clientes no pueden hacer pedidos.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Mensaje de la plataforma: Falta el pago de diciembre'),
        findsOneWidget,
      );
      expect(find.textContaining('Suspendido desde el'), findsOneWidget);
      expect(find.text('contenido'), findsOneWidget);
    });

    testWidgets('sin motivo no muestra el mensaje', (tester) async {
      await tester.pumpWidget(
        _app(
          const RestaurantStatusState(
            status: RestaurantStatus(id: 1, nombre: 'S', suspendido: true),
          ),
        ),
      );
      expect(
        find.textContaining('Tu restaurante está suspendido'),
        findsOneWidget,
      );
      expect(find.textContaining('Mensaje de la plataforma'), findsNothing);
    });

    testWidgets('oculto si está activo o no se sabe', (tester) async {
      for (final state in [
        const RestaurantStatusState(
          status: RestaurantStatus(id: 1, nombre: 'S', suspendido: false),
        ),
        const RestaurantStatusState(),
      ]) {
        await tester.pumpWidget(_app(state));
        expect(
          find.byKey(const Key('restaurant_suspended_banner')),
          findsNothing,
        );
        expect(find.text('contenido'), findsOneWidget);
      }
    });

    RestaurantStatusState membership(
      MembershipNotice notice, {
      bool suspended = false,
    }) => RestaurantStatusState(
      status: RestaurantStatus(
        id: 1,
        nombre: 'S',
        suspendido: suspended,
        membershipNotice: notice,
        membershipEndsOn: DateTime(2026, 12, 9),
      ),
    );

    testWidgets('aviso de membresía por vencer, solo para admins', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(membership(MembershipNotice.expiring), showMembership: true),
      );
      expect(find.byKey(const Key('membership_notice_banner')), findsOneWidget);
      expect(
        find.textContaining('La membresía de tu restaurante vence el'),
        findsOneWidget,
      );
      expect(find.textContaining('9/12/2026'), findsOneWidget);
      expect(find.text('contenido'), findsOneWidget);

      await tester.pumpWidget(_app(membership(MembershipNotice.expiring)));
      expect(find.byKey(const Key('membership_notice_banner')), findsNothing);
      expect(find.text('contenido'), findsOneWidget);
    });

    testWidgets('aviso de membresía vencida', (tester) async {
      await tester.pumpWidget(
        _app(membership(MembershipNotice.expired), showMembership: true),
      );
      expect(
        find.textContaining('La membresía de tu restaurante venció el'),
        findsOneWidget,
      );
    });

    testWidgets('al día no avisa y la suspensión tiene prioridad', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(membership(MembershipNotice.none), showMembership: true),
      );
      expect(find.byKey(const Key('membership_notice_banner')), findsNothing);

      await tester.pumpWidget(
        _app(
          membership(MembershipNotice.expired, suspended: true),
          showMembership: true,
        ),
      );
      expect(
        find.byKey(const Key('restaurant_suspended_banner')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('membership_notice_banner')), findsNothing);
    });

    testWidgets('sin desbordes a 320 dp y letra ×2', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          RestaurantStatusState(
            status: RestaurantStatus(
              id: 1,
              nombre: 'S',
              suspendido: true,
              motivo: 'Falta el pago de la mensualidad de diciembre ' * 4,
              suspendidoEn: DateTime(2026, 12, 2),
            ),
          ),
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('contenido'), findsOneWidget);
    });
  });
}
