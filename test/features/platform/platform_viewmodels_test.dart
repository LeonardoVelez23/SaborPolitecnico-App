import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_admins_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_branches_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurants_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/reactivate_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/renew_membership_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/set_membership_expiry_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/suspend_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_state.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_state.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_viewmodel.dart';

import '../../helpers/platform_fixtures.dart';

void main() {
  late FakePlatformRepository repo;
  setUp(() {
    repo = FakePlatformRepository()
      ..restaurants = [
        restaurant(1, nombre: 'Zeta'),
        restaurant(
          2,
          nombre: 'Beta',
          membership: MembershipStatus.vencida,
          dias: -3,
        ),
      ]
      ..branches = const [
        PlatformBranch(
          id: 10,
          restauranteId: 1,
          nombre: 'Principal',
          direccion: 'Calle 1',
          activa: true,
        ),
        PlatformBranch(
          id: 11,
          restauranteId: 2,
          nombre: 'Norte',
          direccion: 'Calle 2',
          activa: false,
        ),
      ];
  });

  group('RestaurantsViewModel', () {
    RestaurantsViewModel build() =>
        RestaurantsViewModel(GetRestaurantsUseCase(repo));

    test('carga y ordena las vencidas primero', () async {
      final vm = build();
      await vm.load();
      expect(vm.state.status, RestaurantsStatus.ready);
      expect(vm.state.visible.map((r) => r.id), [2, 1]);
      expect(vm.state.summary.vencidas, 1);
      await vm.close();
    });

    test('un error en la primera carga queda como falla y reintenta', () async {
      repo.failure = const NetworkFailure('sin red');
      final vm = build();
      await vm.load();
      expect(vm.state.status, RestaurantsStatus.failure);
      repo.failure = null;
      await vm.load();
      expect(vm.state.status, RestaurantsStatus.ready);
      await vm.close();
    });

    test('un error al recargar conserva la lista', () async {
      final vm = build();
      await vm.load();
      repo.failure = const NetworkFailure('sin red');
      await vm.load();
      expect(vm.state.status, RestaurantsStatus.ready);
      expect(vm.state.restaurants, hasLength(2));
      await vm.close();
    });

    blocTest<RestaurantsViewModel, RestaurantsState>(
      'tocar el mismo resumen vuelve a Todos y la búsqueda filtra',
      build: build,
      act: (vm) async {
        await vm.load();
        vm
          ..toggleFilter(RestaurantFilter.vencidas)
          ..toggleFilter(RestaurantFilter.vencidas)
          ..setQuery('zeta');
      },
      verify: (vm) {
        expect(vm.state.filter, RestaurantFilter.all);
        expect(vm.state.visible.map((r) => r.id), [1]);
      },
    );
  });

  group('RestaurantDetailViewModel', () {
    var changes = 0;
    RestaurantDetailViewModel build({int id = 2}) {
      changes = 0;
      return RestaurantDetailViewModel(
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
      );
    }

    test('carga el restaurante y solo sus sucursales', () async {
      final vm = build();
      await vm.load();
      expect(vm.state.status, RestaurantDetailStatus.ready);
      expect(vm.state.restaurant?.id, 2);
      expect(vm.state.branches.map((b) => b.id), [11]);
      await vm.close();
    });

    test('falla la carga inicial', () async {
      repo.failure = const NetworkFailure('sin red');
      final vm = build();
      await vm.load();
      expect(vm.state.status, RestaurantDetailStatus.failure);
      expect(vm.state.failure, isNotNull);
      await vm.close();
    });

    test('previewRenewal usa la regla del contrato', () async {
      repo.restaurants = [
        restaurant(2, venceEn: DateTime(2026, 12, 31), dias: 28),
      ];
      final vm = build();
      await vm.load();
      expect(vm.previewRenewal(2), DateTime(2027, 2, 28));
      await vm.close();
    });

    test('renovar llama al repositorio, avisa y recarga', () async {
      final vm = build();
      await vm.load();
      repo.calls.clear();
      expect(await vm.renew(3), MembershipChangeOutcome.unchanged);
      expect(repo.calls.first, 'renew2:3');
      expect(repo.calls, containsAll(['get2', 'branches2']));
      expect(changes, 1);
      expect(vm.state.busy, isFalse);
      await vm.close();
    });

    test('renovar informa si reactivó o sigue suspendido', () async {
      repo.restaurants = [
        restaurant(
          2,
          suspendido: true,
          motivo: 'Membresía vencida',
          origen: SuspensionOrigin.membership,
        ),
      ];
      final vm = build();
      await vm.load();
      repo.afterMembershipChange = restaurant(2);
      expect(await vm.renew(1), MembershipChangeOutcome.reactivated);
      repo.afterMembershipChange = restaurant(
        2,
        suspendido: true,
        motivo: 'Pago',
        origen: SuspensionOrigin.manual,
      );
      repo.restaurants = [repo.afterMembershipChange!];
      await vm.load();
      expect(
        await vm.changeExpiry(DateTime(2027, 1, 5)),
        MembershipChangeOutcome.stillSuspended,
      );
      await vm.close();
    });

    test('cambiar y quitar el vencimiento', () async {
      final vm = build();
      await vm.load();
      await vm.changeExpiry(DateTime(2027, 1, 5));
      await vm.changeExpiry(null);
      expect(repo.calls.where((c) => c.startsWith('expiry')), [
        'expiry2:2027-01-05 00:00:00.000',
        'expiry2:null',
      ]);
      await vm.close();
    });

    test('suspender recorta el motivo a 500 y vacío es sin motivo', () async {
      final vm = build();
      await vm.load();
      await vm.suspend(reason: 'x' * 600);
      await vm.suspend(reason: '   ');
      final suspends = repo.calls
          .where((c) => c.startsWith('suspend'))
          .toList();
      expect(suspends[0].length, 'suspend2:'.length + 500);
      expect(suspends[1], 'suspend2:null');
      await vm.close();
    });

    test('reactivar', () async {
      final vm = build();
      await vm.load();
      expect(await vm.reactivate(), isTrue);
      expect(repo.calls, contains('reactivate2'));
      await vm.close();
    });

    test('un error del servidor se muestra y no avisa cambios', () async {
      final vm = build();
      await vm.load();
      repo.failure = const ServerFailure('Solo el superadmin', statusCode: 403);
      expect(await vm.renew(1), isNull);
      expect(vm.state.actionFailure?.message, 'Solo el superadmin');
      expect(vm.state.busy, isFalse);
      expect(changes, 0);
      // La siguiente acción limpia el error.
      repo.failure = null;
      await vm.renew(1);
      expect(vm.state.actionFailure, isNull);
      await vm.close();
    });
  });
}
