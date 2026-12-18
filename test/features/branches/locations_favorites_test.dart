import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/shell/favorite_actions.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository_impl.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/locations_filter.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/nearest_branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/locations_view.dart';

import '../../helpers/branch_fixtures.dart';
import '../../helpers/fake_tile_provider.dart';
import '../../helpers/location_fakes.dart';

const _phone = GeoPoint(-0.8460, -80.1650);

const _openNear = Branch(
  id: 10,
  nombre: 'Cerca',
  direccion: 'Calle 1',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8462,
  longitud: -80.1652,
);

const _openFar = Branch(
  id: 11,
  nombre: 'Lejos',
  direccion: 'Calle 2',
  restauranteId: 2,
  restauranteNombre: 'Parrilla',
  abierta: true,
  latitud: -0.8600,
  longitud: -80.1800,
);

const _closedNear = Branch(
  id: 12,
  nombre: 'Cerrada Cerca',
  direccion: 'Calle 3',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: false,
  latitud: -0.8465,
  longitud: -80.1655,
);

const _closedFar = Branch(
  id: 13,
  nombre: 'Cerrada Lejos',
  direccion: 'Calle 4',
  restauranteId: 2,
  restauranteNombre: 'Parrilla',
  abierta: false,
  latitud: -0.8700,
  longitud: -80.1900,
);

void main() {
  group('LocationsViewModel — filtro de favoritos', () {
    test(
      'toggleOnlyFavorites alterna el filtro, actualiza hasActiveFilters y clearFilters lo reinicia',
      () {
        final vm = LocationsViewModel();
        addTearDown(vm.close);

        expect(vm.state.onlyFavorites, isFalse);
        expect(vm.state.hasActiveFilters, isFalse);

        vm.toggleOnlyFavorites();
        expect(vm.state.onlyFavorites, isTrue);
        expect(vm.state.hasActiveFilters, isTrue);

        vm.clearFilters();
        expect(vm.state.onlyFavorites, isFalse);
        expect(vm.state.hasActiveFilters, isFalse);

        const base = LocationsState();
        expect(base, isNot(equals(base.copyWith(onlyFavorites: true))));
      },
    );
  });

  group('filterAndSortLocations — favoritos', () {
    const all = [_openNear, _openFar, _closedNear, _closedFar];
    const distances = <int, double>{10: 100, 11: 900, 12: 150, 13: 1500};

    test(
      'ordena favoritos primero dentro de abiertos y dentro de cerrados sin romper el orden por distancia',
      () {
        final sorted = filterAndSortLocations(
          all,
          distances: distances,
          favoriteIds: const {11, 13},
        );

        // Abiertos: primero el favorito (11), luego el resto por distancia (10).
        // Cerrados: primero el favorito (13), luego el resto por distancia (12).
        expect(sorted.map((b) => b.id).toList(), [11, 10, 13, 12]);
      },
    );

    test(
      'con varios favoritos respeta la distancia entre favoritos y entre no favoritos',
      () {
        const openMid = Branch(
          id: 14,
          nombre: 'Media',
          direccion: 'Calle 5',
          restauranteId: 3,
          restauranteNombre: 'Café',
          abierta: true,
        );
        final sorted = filterAndSortLocations(
          [_openFar, _openNear, openMid],
          distances: const {10: 100, 11: 900, 14: 400},
          favoriteIds: const {11, 14},
        );

        // Favoritos abiertos por distancia: 14 (400m) antes de 11 (900m);
        // luego no favorito 10 (100m).
        expect(sorted.map((b) => b.id).toList(), [14, 11, 10]);
      },
    );

    test('onlyFavorites muestra solo locales favoritos', () {
      final filtered = filterAndSortLocations(
        all,
        distances: distances,
        onlyFavorites: true,
        favoriteIds: const {11, 12},
      );
      expect(filtered.map((b) => b.id).toList(), [11, 12]);
    });
  });

  group('LocationsView — favoritos en tarjeta, tarjeta flotante y chip', () {
    testWidgets(
      'chip Favoritos y corazones en LocationCard y LocationFloatingCard funcionan con Deshacer',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(400, 1200);

        final branchRepo = FakeBranchesRepository(
          branches: const [_openNear, _openFar],
        );
        final branchVm = BranchViewModel(
          LoadBranchesUseCase(branchRepo),
          SaveBranchUseCase(branchRepo),
          LocateBranchesUseCase(FakeLocationProvider(_phone)),
        );
        addTearDown(branchVm.close);
        await branchVm.load();

        final favoritesVm = FavoritesViewModel(
          FavoritesRepositoryImpl(MemoryKeyValueStore()),
        );
        addTearDown(favoritesVm.close);
        await favoritesVm.load();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: branchVm),
                BlocProvider(create: (_) => LocationsViewModel()),
                BlocProvider.value(value: favoritesVm),
              ],
              child: Builder(
                builder: (context) {
                  final favIds = context.select<FavoritesViewModel, Set<int>>(
                    (vm) => vm.state.branchIds,
                  );
                  return LocationsView(
                    favoriteBranchIds: favIds,
                    favoriteAction: (branch, {floating = false}) =>
                        BranchFavoriteButton(
                          key: Key(
                            floating
                                ? 'location_floating_favorite_${branch.id}'
                                : 'location_favorite_${branch.id}',
                          ),
                          branchId: branch.id,
                        ),
                    onChoose: (_) async {},
                    tileProvider: FakeTileProvider(),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Expandir panel para ver filtros y lista.
        await tester.tap(find.byKey(const Key('locations_sheet_handle')));
        await tester.pumpAndSettle();

        // Activar chip Favoritos sin favoritos -> estado vacío.
        await tester.tap(find.byKey(const Key('locations_filter_favorites')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('locations_filter_empty')), findsOneWidget);
        expect(find.text('Aún no tienes locales favoritos'), findsOneWidget);

        // Quitar filtros muestra ambos locales.
        await tester.tap(find.byKey(const Key('locations_clear_filters')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('location_row_10')), findsOneWidget);
        expect(find.byKey(const Key('location_row_11')), findsOneWidget);

        // Marcar el local más lejano (11) como favorito: pasa arriba de 10.
        final fav11 = find.byKey(const Key('location_favorite_11'));
        await tester.ensureVisible(fav11);
        await tester.pumpAndSettle();
        expect(tester.getSize(fav11).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(fav11).height, greaterThanOrEqualTo(48));

        await tester.tap(fav11);
        await tester.pumpAndSettle();
        expect(find.text('Guardado en favoritos'), findsOneWidget);
        expect(
          tester.getTopLeft(find.byKey(const Key('location_row_11'))).dy,
          lessThan(
            tester.getTopLeft(find.byKey(const Key('location_row_10'))).dy,
          ),
        );

        // Abrir tarjeta flotante de 11 y quitar favorito desde ahí.
        await tester.tap(find.byKey(const Key('location_row_11')));
        await tester.pumpAndSettle();
        final floatingFav = find.byKey(
          const Key('location_floating_favorite_11'),
        );
        expect(floatingFav, findsOneWidget);
        expect(tester.getSize(floatingFav).height, greaterThanOrEqualTo(48));

        await tester.tap(floatingFav);
        await tester.pumpAndSettle();
        expect(favoritesVm.state.isBranchFavorite(11), isFalse);
        expect(find.text('Quitado de favoritos'), findsOneWidget);

        // Deshacer vuelve a marcar 11 como favorito.
        await tester.tap(find.text('Deshacer'));
        await tester.pumpAndSettle();
        expect(favoritesVm.state.isBranchFavorite(11), isTrue);
      },
    );
  });
}
