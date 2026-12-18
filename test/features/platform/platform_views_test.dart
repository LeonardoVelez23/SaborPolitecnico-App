import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_admins_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_branches_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurants_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/reactivate_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/renew_membership_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/set_membership_expiry_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/suspend_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurant_detail_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurants_view.dart';

import '../../helpers/platform_fixtures.dart';

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  home: home,
);

FakePlatformRepository _repo() => FakePlatformRepository()
  ..restaurants = [
    restaurant(
      1,
      nombre: 'Sabor Politécnico',
      membership: MembershipStatus.alDia,
      venceEn: DateTime(2027, 3, 1),
      dias: 88,
      sucursales: 2,
    ),
    restaurant(
      2,
      nombre: 'Café Central',
      membership: MembershipStatus.vencida,
      venceEn: DateTime(2026, 11, 28),
      dias: -5,
      suspendido: true,
      motivo: 'Pago mensual pendiente',
    ),
    restaurant(
      3,
      nombre: 'Marisquería',
      membership: MembershipStatus.porVencer,
      venceEn: DateTime(2026, 12, 6),
      dias: 3,
    ),
    restaurant(4, nombre: 'Parrilla', membership: MembershipStatus.sinFecha),
  ]
  ..branches = const [
    PlatformBranch(
      id: 10,
      restauranteId: 1,
      nombre: 'Principal',
      direccion: 'Av. Central 123',
      activa: true,
    ),
    PlatformBranch(
      id: 11,
      restauranteId: 1,
      nombre: 'Norte',
      direccion: 'Calle Norte 4',
      activa: false,
    ),
  ];

void _bigScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(900, 2600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('lista', () {
    late FakePlatformRepository repo;
    late RestaurantsViewModel vm;
    int? opened;
    var created = 0;

    Future<void> pump(WidgetTester tester) async {
      _bigScreen(tester);
      repo = _repo();
      vm = RestaurantsViewModel(GetRestaurantsUseCase(repo))..load();
      opened = null;
      created = 0;
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: RestaurantsView(
              onOpen: (id) => opened = id,
              onCreate: () => created++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('muestra el resumen, las tarjetas ordenadas y sus datos', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Restaurantes'), findsWidgets);
      expect(
        find.descendant(
          of: find.byKey(const Key('summary_vencidas')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      // Orden: vencida, por vencer, resto por nombre.
      final names = tester
          .widgetList<Text>(
            find.descendant(of: find.byType(Card), matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .where(
            (d) => const [
              'Café Central',
              'Marisquería',
              'Parrilla',
              'Sabor Politécnico',
            ].contains(d),
          )
          .toList();
      expect(names, [
        'Café Central',
        'Marisquería',
        'Parrilla',
        'Sabor Politécnico',
      ]);
      expect(find.text('Venció hace 5 días'), findsOneWidget);
      expect(find.text('Vence en 3 días'), findsOneWidget);
      expect(find.text('Sin fecha'), findsWidgets);
      expect(find.text('Al día'), findsWidgets);
      expect(find.text('2 sucursales'), findsOneWidget);
      expect(find.text('Motivo: Pago mensual pendiente'), findsOneWidget);
      await vm.close();
    });

    testWidgets('tocar un resumen filtra y otra vez quita el filtro', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('summary_vencidas')));
      await tester.pump();
      expect(find.byKey(const Key('restaurant_2')), findsOneWidget);
      expect(find.byKey(const Key('restaurant_1')), findsNothing);
      await tester.tap(find.byKey(const Key('summary_vencidas')));
      await tester.pump();
      expect(find.byKey(const Key('restaurant_1')), findsOneWidget);
      await vm.close();
    });

    testWidgets('filtros por chip y búsqueda sin resultados', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('filter_sinFecha')));
      await tester.pump();
      expect(find.byKey(const Key('restaurant_4')), findsOneWidget);
      expect(find.byKey(const Key('restaurant_1')), findsNothing);

      await tester.tap(find.byKey(const Key('filter_all')));
      await tester.enterText(find.byKey(const Key('restaurant_search')), 'zzz');
      await tester.pump();
      expect(find.text('Sin resultados'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('clear_filters')));
      await tester.tap(find.byKey(const Key('clear_filters')));
      await tester.pump();
      expect(find.byKey(const Key('restaurant_1')), findsOneWidget);
      await vm.close();
    });

    testWidgets('tocar una tarjeta abre el detalle', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('restaurant_3')));
      expect(opened, 3);
      await vm.close();
    });

    testWidgets('error de carga con Reintentar', (tester) async {
      _bigScreen(tester);
      repo = _repo()..failure = const NetworkFailure('sin red');
      vm = RestaurantsViewModel(GetRestaurantsUseCase(repo))..load();
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: RestaurantsView(onOpen: (_) {}, onCreate: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      await vm.close();
    });

    testWidgets('vacío', (tester) async {
      _bigScreen(tester);
      repo = FakePlatformRepository();
      vm = RestaurantsViewModel(GetRestaurantsUseCase(repo))..load();
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: RestaurantsView(onOpen: (_) {}, onCreate: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay restaurantes'), findsOneWidget);
      await vm.close();
    });
  });

  group('detalle', () {
    late FakePlatformRepository repo;
    late RestaurantDetailViewModel vm;
    var changes = 0;

    Future<void> pump(
      WidgetTester tester,
      int id, {
      List<Restaurant>? restaurants,
    }) async {
      _bigScreen(tester);
      repo = _repo();
      if (restaurants != null) repo.restaurants = restaurants;
      changes = 0;
      vm = RestaurantDetailViewModel(
        GetRestaurantUseCase(repo),
        GetRestaurantBranchesUseCase(repo),
        RenewMembershipUseCase(repo),
        SetMembershipExpiryUseCase(repo),
        SuspendRestaurantUseCase(repo),
        ReactivateRestaurantUseCase(repo),
        GetRestaurantAdminsUseCase(repo),
        restaurantId: id,
        onChanged: () => changes++,
        now: () => DateTime.utc(2026, 12, 3, 15),
      )..load();
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: RestaurantDetailView(
              onEdit: (_) async => false,
              onAddBranch: () async => false,
              onAddAdmin: () async => false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('datos, membresía y sucursales con su estado', (tester) async {
      await pump(tester, 1);
      expect(find.text('Sabor Politécnico'), findsWidgets);
      expect(find.text('Principal'), findsOneWidget);
      expect(find.text('Av. Central 123'), findsOneWidget);
      expect(find.text('Activa'), findsOneWidget);
      expect(find.text('Inactiva'), findsOneWidget);
      expect(find.byKey(const Key('action_suspend')), findsOneWidget);
      expect(find.byKey(const Key('action_reactivate')), findsNothing);
      await vm.close();
    });

    testWidgets('renovar muestra la fecha resultante y llama al servidor', (
      tester,
    ) async {
      await pump(tester, 1);
      await tester.tap(find.byKey(const Key('action_renew')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('renew_result')), findsOneWidget);
      await tester.tap(find.byKey(const Key('renew_6')));
      await tester.pump();
      // 2027-03-01 + 6 meses.
      expect(
        tester.widget<Text>(find.byKey(const Key('renew_result'))).data,
        contains('1/9/2027'),
      );
      await tester.tap(find.byKey(const Key('renew_confirm')));
      await tester.pumpAndSettle();
      expect(repo.calls, contains('renew1:6'));
      expect(changes, 1);
      expect(find.text('Cambios guardados'), findsOneWidget);
      await vm.close();
    });

    testWidgets('suspendido por membresía: texto y renovar reactiva', (
      tester,
    ) async {
      await pump(
        tester,
        2,
        restaurants: [
          restaurant(
            2,
            nombre: 'Café Central',
            suspendido: true,
            motivo: 'Membresía vencida',
            origen: SuspensionOrigin.membership,
          ),
        ],
      );
      expect(
        find.text('Suspendido automáticamente: membresía vencida'),
        findsOneWidget,
      );
      repo.afterMembershipChange = restaurant(2, nombre: 'Café Central');
      await tester.tap(find.byKey(const Key('action_renew')));
      await tester.pumpAndSettle();
      expect(
        find.text('Al renovar se reactivará automáticamente.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('renew_confirm')));
      await tester.pumpAndSettle();
      expect(
        find.text('Membresía renovada y restaurante reactivado'),
        findsOneWidget,
      );
      await vm.close();
    });

    testWidgets('suspendido manual: renovar avisa y ofrece reactivar', (
      tester,
    ) async {
      final manual = restaurant(
        2,
        nombre: 'Café Central',
        suspendido: true,
        motivo: 'Pago pendiente',
        origen: SuspensionOrigin.manual,
      );
      await pump(tester, 2, restaurants: [manual]);
      repo.afterMembershipChange = manual;
      await tester.tap(find.byKey(const Key('action_renew')));
      await tester.pumpAndSettle();
      expect(
        find.text('Está suspendido por otro motivo: renovar no lo reactiva.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('renew_confirm')));
      await tester.pumpAndSettle();
      expect(
        find.text('Membresía renovada. Sigue suspendido por: Pago pendiente'),
        findsOneWidget,
      );
      await tester.tap(find.text('Reactivar').last);
      await tester.pumpAndSettle();
      expect(find.text('¿Reactivar Café Central?'), findsOneWidget);
      await vm.close();
    });

    testWidgets('suspender con un motivo sugerido', (tester) async {
      await pump(tester, 1);
      await tester.tap(find.byKey(const Key('action_suspend')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Incumplimiento de contrato'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('suspend_confirm')));
      await tester.pumpAndSettle();
      expect(repo.calls, contains('suspend1:Incumplimiento de contrato'));
      await vm.close();
    });

    testWidgets('suspendido: reactivar pide confirmación', (tester) async {
      await pump(tester, 2);
      expect(find.byKey(const Key('action_suspend')), findsNothing);
      await tester.tap(find.byKey(const Key('action_reactivate')));
      await tester.pumpAndSettle();
      expect(find.text('¿Reactivar Café Central?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reactivate_confirm')));
      await tester.pumpAndSettle();
      expect(repo.calls, contains('reactivate2'));
      await vm.close();
    });

    testWidgets('un error del servidor se ve en pantalla', (tester) async {
      await pump(tester, 1);
      repo.failure = const ServerFailure('Solo el superadmin', statusCode: 403);
      await tester.tap(find.byKey(const Key('action_renew')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('renew_confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Solo el superadmin'), findsOneWidget);
      expect(find.text('Cambios guardados'), findsNothing);
      await vm.close();
    });

    testWidgets('cambiar vencimiento ofrece quitar la fecha', (tester) async {
      await pump(tester, 1);
      await tester.tap(find.byKey(const Key('action_expiry')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expiry_remove')));
      await tester.pumpAndSettle();
      expect(repo.calls, contains('expiry1:null'));
      await vm.close();
    });
  });
}
