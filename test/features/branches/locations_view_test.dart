import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_schedule.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/nearest_branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/recommend_branches_usecase.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/locations_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/open_directions.dart';

import '../../helpers/branch_fixtures.dart';
import '../../helpers/fake_tile_provider.dart';

const _phone = GeoPoint(-0.8460, -80.1650);

// Lunes 2026-11-30 a las 15:00
final _mondayAfternoon = DateTime(2026, 11, 30, 15);

final _centroSchedule = BranchSchedule.fromJson({
  'lunes': [
    ['08:00', '22:00'],
  ],
})!;

final _campusSchedule = BranchSchedule.fromJson({
  'lunes': [
    ['08:00', '14:00'],
    ['18:00', '22:00'],
  ],
})!;

final _centro = Branch(
  id: 10,
  nombre: 'Centro',
  direccion: 'Calle Bolívar 123',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8462,
  longitud: -80.1652,
  horario: _centroSchedule,
);

final _centroResenas = Branch(
  id: 10,
  nombre: 'Centro',
  direccion: 'Calle Bolívar 123',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8462,
  longitud: -80.1652,
  horario: _centroSchedule,
  googlePlaceId: 'ChIJcentro',
);

final _campus = Branch(
  id: 11,
  nombre: 'Campus',
  direccion: 'Campus ESPAM',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: false,
  latitud: -0.8270,
  longitud: -80.1860,
  horario: _campusSchedule,
);

const _cafeteria = Branch(
  id: 12,
  nombre: 'Sin mapa',
  direccion: 'Av. Los Estudiantes',
  restauranteId: 2,
  restauranteNombre: 'Cafetería Central',
  abierta: true,
);

const _parrilla = Branch(
  id: 13,
  nombre: 'Sucursal Norte Politécnica',
  direccion: 'Av. 10 de Agosto',
  restauranteId: 3,
  restauranteNombre: 'La Parrilla del Campus Largo',
  abierta: true,
  latitud: -0.8550,
  longitud: -80.1740,
);

class _FakeLocation implements LocationProvider {
  _FakeLocation([this.position]);

  GeoPoint? position;
  int calls = 0;

  @override
  Future<GeoPoint?> currentPosition() async {
    calls++;
    return position;
  }

  @override
  Stream<GeoPoint> refinedPositions() => const Stream.empty();
}

BranchViewModel _viewModel(
  FakeBranchesRepository repository, [
  LocationProvider? location,
]) => BranchViewModel(
  LoadBranchesUseCase(repository),
  SaveBranchUseCase(repository),
  location == null ? null : LocateBranchesUseCase(location),
);

Widget _app({
  required BranchViewModel viewModel,
  required Future<void> Function(Branch) onChoose,
  TileProvider? tileProvider,
  bool showMapTiles = true,
  ExternalUriLauncher? launchUri,
  TargetPlatform? platform,
  ThemeData? theme,
  double textScale = 1.0,
  bool disableAnimations = false,
  MapController? mapController,
  DateTime? now,
  LocationsViewModel Function()? createLocations,
}) => MaterialApp(
  theme: theme ?? AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: disableAnimations,
    ),
    child: child!,
  ),
  home: MultiBlocProvider(
    providers: [
      BlocProvider.value(value: viewModel),
      BlocProvider(
        create: (_) => createLocations?.call() ?? LocationsViewModel(),
      ),
    ],
    child: LocationsView(
      onChoose: onChoose,
      tileProvider: tileProvider ?? FakeTileProvider(),
      showMapTiles: showMapTiles,
      launchUri: launchUri ?? (_) async => true,
      platform: platform,
      mapController: mapController,
      now: now ?? _mondayAfternoon,
    ),
  ),
);

/// Expande el panel tocando el asa (pasa de medio a expandido).
Future<void> _expandSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('locations_sheet_handle')));
  await tester.pumpAndSettle();
}

void main() {
  group('LocationsView', () {
    testWidgets(
      'muestra horario útil, distancia, tiempo estimado, atribución OSM y resalta el más cercano',
      (tester) async {
        final vm = _viewModel(
          FakeBranchesRepository(branches: [_campus, _centro]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(_app(viewModel: vm, onChoose: (_) async {}));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(AppBar, 'Locales'), findsOneWidget);
        expect(find.text(MapConstants.attributionText), findsOneWidget);
        expect(find.byKey(const Key('user_location_marker')), findsOneWidget);
        expect(find.byKey(const Key('location_marker_10')), findsOneWidget);
        expect(
          find.byKey(const Key('location_nearest_badge_10')),
          findsOneWidget,
        );

        // Semántica resumida del mapa (sin bloquear botones ni panel).
        final semantics = tester.widget<Semantics>(
          find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                w.properties.label == 'Mapa con 2 locales' &&
                w.excludeSemantics,
          ),
        );
        expect(semantics.properties.label, 'Mapa con 2 locales');

        // Expandimos el panel para inspeccionar ambas tarjetas.
        await _expandSheet(tester);

        expect(find.text('Abierto · cierra a las 22:00'), findsOneWidget);
        expect(find.text('Cerrado · abre hoy a las 18:00'), findsOneWidget);
        expect(find.text('Más cercano'), findsOneWidget);
        expect(find.text('a 30 m'), findsOneWidget);
        expect(find.text('≈ 1 min a pie'), findsOneWidget);
        expect(find.text('a 3,1 km'), findsOneWidget);
        // Campus está a 3,1 km (> 3 km): solo tiempo en auto.
        expect(find.text('≈ 8 min en auto'), findsOneWidget);

        // El abierto y más cercano aparece antes en la lista.
        expect(
          tester.getTopLeft(find.byKey(const Key('location_row_10'))).dy,
          lessThan(
            tester.getTopLeft(find.byKey(const Key('location_row_11'))).dy,
          ),
        );

        // Objetivos táctiles de al menos 48 dp.
        expect(
          tester.getSize(find.byKey(const Key('location_choose_10'))).height,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester
              .getSize(find.byKey(const Key('location_directions_10')))
              .height,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester
              .getSize(find.byKey(const Key('locations_sheet_handle')))
              .height,
          greaterThanOrEqualTo(48),
        );
      },
    );

    testWidgets(
      'tarjeta flotante se abre al tocar marcador, etiqueta o fila y se cierra con botón o mapa',
      (tester) async {
        final mapController = MapController();
        addTearDown(mapController.dispose);

        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _campus]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        final chosen = <int>[];
        final openedUris = <Uri>[];
        await tester.pumpWidget(
          _app(
            viewModel: vm,
            mapController: mapController,
            disableAnimations: true,
            onChoose: (b) async => chosen.add(b.id),
            launchUri: (uri) async {
              openedUris.add(uri);
              return true;
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('location_floating_card')), findsNothing);

        // 1. Tocar el marcador abre la tarjeta flotante con horario, distancia,
        //    tiempo estimado y botones Elegir y Cómo llegar.
        await tester.tap(find.byKey(const Key('location_pin_10')));
        await tester.pumpAndSettle();

        final card = find.byKey(const Key('location_floating_card'));
        expect(card, findsOneWidget);
        expect(
          find.descendant(of: card, matching: find.text('Sabor Politécnico')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('Centro')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text('Abierto · cierra a las 22:00'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('a 30 m')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('≈ 1 min a pie')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('location_floating_choose_10')));
        await tester.pumpAndSettle();
        expect(chosen, [10]);

        await tester.tap(
          find.byKey(const Key('location_floating_directions_10')),
        );
        await tester.pumpAndSettle();
        expect(openedUris, isNotEmpty);

        // 2. Botón cerrar (≥ 48 dp) cierra la tarjeta.
        final closeBtn = find.byKey(const Key('location_floating_card_close'));
        expect(tester.getSize(closeBtn).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(closeBtn).width, greaterThanOrEqualTo(48));
        await tester.tap(closeBtn);
        await tester.pumpAndSettle();
        expect(card, findsNothing);

        // 3. Tocar la etiqueta bajo el pin hace lo mismo que tocar el pin.
        await tester.tap(find.byKey(const Key('location_label_10')));
        await tester.pumpAndSettle();
        expect(card, findsOneWidget);

        // 4. Tocar el mapa vacío cierra la tarjeta (flutter_map espera la
        //    ventana de doble toque antes de emitir onTap).
        await tester.tapAt(const Offset(100, 120));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(card, findsNothing);

        // 5. Tocar una fila de la lista centra el mapa y abre la tarjeta.
        await _expandSheet(tester); // de contraído a medio
        await _expandSheet(tester); // de medio a expandido
        await tester.drag(
          find.byKey(const Key('locations_list')),
          const Offset(0, -260),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('location_row_11')));
        await tester.pumpAndSettle();

        expect(card, findsOneWidget);
        expect(
          find.descendant(of: card, matching: find.text('Campus')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text('Cerrado · abre hoy a las 18:00'),
          ),
          findsOneWidget,
        );
        expect(
          mapController.camera.center.latitude,
          closeTo(_campus.latitud!, 0.001),
        );
      },
    );

    testWidgets(
      'etiquetas sobre el mapa respetan el zoom, cortan a 18 caracteres y excluyen semántica',
      (tester) async {
        final mapController = MapController();
        addTearDown(mapController.dispose);

        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _campus, _parrilla]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          _app(
            viewModel: vm,
            mapController: mapController,
            disableAnimations: true,
            onChoose: (_) async {},
          ),
        );
        await tester.pumpAndSettle();

        // Con zoom 15 se ven todas las etiquetas dentro del viewport.
        mapController.move(const LatLng(-0.8505, -80.1695), 15);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('location_label_10')), findsOneWidget);
        expect(find.byKey(const Key('location_label_13')), findsOneWidget);

        // La etiqueta larga se corta a ≤ 18 caracteres con "…".
        final longLabel = tester.widget<Text>(
          find.descendant(
            of: find.byKey(const Key('location_label_13')),
            matching: find.byType(Text),
          ),
        );
        expect(longLabel.data!.length, lessThanOrEqualTo(18));
        expect(longLabel.data!.endsWith('…'), isTrue);

        // Las etiquetas están excluidas de la semántica.
        expect(
          find.ancestor(
            of: find.byKey(const Key('location_label_10')),
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );

        // Al bajar el zoom por debajo de 15 con 2 locales bien separados:
        // solo se ve la etiqueta del más cercano (10) y no la de Campus (11).
        mapController.move(const LatLng(-0.836, -80.175), 14.2);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('location_label_10')), findsOneWidget);
        expect(find.byKey(const Key('location_label_11')), findsNothing);

        // Al seleccionar Campus, aparece también su etiqueta aunque zoom < 15.
        await tester.tap(find.byKey(const Key('location_pin_11')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('location_label_11')), findsOneWidget);
      },
    );

    testWidgets(
      'agrupado al alejar el mapa muestra círculo con cantidad y al tocarlo acerca',
      (tester) async {
        final mapController = MapController();
        addTearDown(mapController.dispose);

        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _campus, _parrilla]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          _app(
            viewModel: vm,
            mapController: mapController,
            disableAnimations: true,
            onChoose: (_) async {},
          ),
        );
        await tester.pumpAndSettle();

        // Alejamos a zoom 9: los 3 locales se agrupan en un solo círculo "3".
        mapController.move(const LatLng(-0.84, -80.17), 9);
        await tester.pumpAndSettle();

        final cluster = find.byKey(const Key('location_cluster_circle'));
        expect(cluster, findsOneWidget);
        expect(
          find.descendant(of: cluster, matching: find.text('3')),
          findsOneWidget,
        );

        // Al tocar el círculo, el mapa se acerca.
        await tester.tap(cluster);
        await tester.pumpAndSettle();
        expect(mapController.camera.zoom, greaterThan(9));
      },
    );

    testWidgets(
      'filtros rápidos, buscador y estado vacío con Quitar filtros afectan mapa y lista',
      (tester) async {
        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _campus, _cafeteria]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          _app(viewModel: vm, disableAnimations: true, onChoose: (_) async {}),
        );
        await tester.pumpAndSettle();
        await _expandSheet(tester);

        // Hay 2 restaurantes -> aparecen chips de restaurante y "Abiertos ahora".
        expect(find.byKey(const Key('locations_filter_open')), findsOneWidget);
        expect(
          find.byKey(const Key('locations_filter_restaurant_1')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('locations_filter_restaurant_2')),
          findsOneWidget,
        );

        // Activar "Abiertos ahora" oculta Campus (cerrado) de lista y mapa.
        await tester.tap(find.byKey(const Key('locations_filter_open')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('location_row_10')), findsOneWidget);
        expect(find.byKey(const Key('location_row_12')), findsOneWidget);
        expect(find.byKey(const Key('location_row_11')), findsNothing);
        expect(find.byKey(const Key('location_marker_11')), findsNothing);

        // Filtrar por Cafetería Central (id 2) -> mapa sin marcadores (sin coords).
        await tester.tap(
          find.byKey(const Key('locations_filter_restaurant_2')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('location_row_12')), findsOneWidget);
        expect(find.byKey(const Key('location_row_10')), findsNothing);
        expect(find.byKey(const Key('location_marker_10')), findsNothing);

        // Buscar algo inexistente -> estado vacío con botón "Quitar filtros".
        await tester.enterText(
          find.byKey(const Key('locations_search_field')),
          'nada que coincida',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('locations_filter_empty')), findsOneWidget);
        expect(find.text('Quitar filtros'), findsOneWidget);

        // Quitar filtros restaura todo en lista y mapa.
        await tester.tap(find.byKey(const Key('locations_clear_filters')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('locations_filter_empty')), findsNothing);
        expect(find.byKey(const Key('location_row_10')), findsOneWidget);
        expect(find.byKey(const Key('location_marker_10')), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const Key('location_row_11')),
          150,
          scrollable: find
              .descendant(
                of: find.byKey(const Key('locations_list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(find.byKey(const Key('location_row_11')), findsOneWidget);
      },
    );

    testWidgets('con un solo restaurante no se muestran chips de restaurante', (
      tester,
    ) async {
      final vm = _viewModel(
        FakeBranchesRepository(branches: [_centro, _campus]),
      );
      addTearDown(vm.close);
      await vm.load();

      await tester.pumpWidget(_app(viewModel: vm, onChoose: (_) async {}));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('locations_filter_open')), findsOneWidget);
      expect(
        find.byKey(const Key('locations_filter_restaurant_1')),
        findsNothing,
      );
    });

    testWidgets(
      'botones Mi ubicación y Ver todos funcionan y tienen tooltip/etiqueta y 48 dp',
      (tester) async {
        final mapController = MapController();
        addTearDown(mapController.dispose);

        final location = _FakeLocation(null);
        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _campus]),
          location,
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          _app(
            viewModel: vm,
            mapController: mapController,
            disableAnimations: true,
            onChoose: (_) async {},
          ),
        );
        await tester.pumpAndSettle();

        final myLocFab = find.byKey(const Key('locations_my_location_fab'));
        final fitAllFab = find.byKey(const Key('locations_fit_all_fab'));
        expect(myLocFab, findsOneWidget);
        expect(fitAllFab, findsOneWidget);
        expect(tester.getSize(myLocFab).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(fitAllFab).height, greaterThanOrEqualTo(48));
        expect(
          tester.widget<FloatingActionButton>(myLocFab).tooltip,
          'Mi ubicación',
        );
        expect(
          tester.widget<FloatingActionButton>(fitAllFab).tooltip,
          'Ver todos',
        );

        // Sin permiso: Mi ubicación muestra explicación en SnackBar.
        await tester.tap(myLocFab);
        await tester.pumpAndSettle();
        expect(find.textContaining('Activa la ubicación'), findsOneWidget);

        // Ahora el usuario concede el permiso: Mi ubicación centra en él.
        location.position = _phone;
        await tester.tap(myLocFab);
        await tester.pumpAndSettle();
        expect(
          mapController.camera.center.latitude,
          closeTo(_phone.latitude, 0.001),
        );
        expect(
          mapController.camera.center.longitude,
          closeTo(_phone.longitude, 0.001),
        );

        // Ver todos encuadra las dos sucursales visibles (centro intermedio).
        await tester.tap(fitAllFab);
        await tester.pumpAndSettle();
        expect(
          mapController.camera.center.latitude,
          closeTo((_centro.latitud! + _campus.latitud!) / 2, 0.01),
        );
      },
    );

    testWidgets(
      'panel alterna estados con el asa accesible y en horizontal usa vista lado a lado',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(360, 800);

        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _campus]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          _app(viewModel: vm, disableAnimations: true, onChoose: (_) async {}),
        );
        await tester.pumpAndSettle();

        final surface = find.byKey(const Key('locations_sheet_surface'));
        final handle = find.byKey(const Key('locations_sheet_handle'));

        final mediumHeight = tester.getSize(surface).height;

        // Medio -> Expandido
        await tester.tap(handle);
        await tester.pumpAndSettle();
        final expandedHeight = tester.getSize(surface).height;
        expect(expandedHeight, greaterThan(mediumHeight));

        // Expandido -> Contraído
        await tester.tap(handle);
        await tester.pumpAndSettle();
        final collapsedHeight = tester.getSize(surface).height;
        expect(collapsedHeight, lessThan(mediumHeight));

        // En horizontal (800×360) mantiene vista lado a lado sin panel deslizable.
        tester.view.physicalSize = const Size(800, 360);
        await tester.pumpAndSettle();
        expect(find.byType(DraggableScrollableSheet), findsNothing);
        expect(find.byType(VerticalDivider), findsOneWidget);
      },
    );

    testWidgets(
      'panel con letra ×2 arranca más alto y en teléfono pequeño no tiene desbordes',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(360, 800);

        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _campus, _cafeteria]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        // En pantalla estándar: comparamos altura inicial con letra 1.0 vs 2.0.
        await tester.pumpWidget(
          _app(
            viewModel: vm,
            onChoose: (_) async {},
            textScale: 1.0,
            disableAnimations: true,
          ),
        );
        await tester.pumpAndSettle();
        final normalSheetHeight = tester
            .getSize(find.byKey(const Key('locations_sheet_surface')))
            .height;

        final errors = <FlutterErrorDetails>[];
        final previous = FlutterError.onError;
        FlutterError.onError = errors.add;
        try {
          // Montamos una instancia nueva con letra ×2 (como al abrir la app
          // con accesibilidad activada).
          await tester.pumpWidget(
            KeyedSubtree(
              key: UniqueKey(),
              child: _app(
                viewModel: vm,
                onChoose: (_) async {},
                textScale: 2.0,
                disableAnimations: true,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final largeSheetHeight = tester
              .getSize(find.byKey(const Key('locations_sheet_surface')))
              .height;
          expect(largeSheetHeight, greaterThan(normalSheetHeight));

          // En teléfono pequeño (320×568) con letra ×2 tampoco debe desbordar,
          // ni al abrir la tarjeta flotante desde una fila.
          tester.view.physicalSize = const Size(320, 568);
          await tester.pumpAndSettle();

          await _expandSheet(tester);
          await tester.drag(
            find.byKey(const Key('locations_list')),
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();
          final row10 = find.byKey(const Key('location_row_10'));
          await tester.tapAt(tester.getTopLeft(row10) + const Offset(24, 24));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('location_floating_card')),
            findsOneWidget,
          );
        } finally {
          FlutterError.onError = previous;
        }
        expect(errors, isEmpty);
      },
    );

    testWidgets('estados de carga, error con Reintentar y vacío', (
      tester,
    ) async {
      final repo = FakeBranchesRepository(
        failure: const NetworkFailure('Sin conexión'),
      );
      final vm = _viewModel(repo);
      addTearDown(vm.close);

      await tester.pumpWidget(_app(viewModel: vm, onChoose: (_) async {}));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await vm.load();
      await tester.pumpAndSettle();
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);

      final emptyVm = _viewModel(FakeBranchesRepository(branches: const []));
      addTearDown(emptyVm.close);
      await emptyVm.load();
      await tester.pumpWidget(_app(viewModel: emptyVm, onChoose: (_) async {}));
      await tester.pumpAndSettle();
      expect(find.text('Aún no hay restaurantes disponibles'), findsOneWidget);
    });

    testWidgets('sin conexión las teselas fallan pero la lista se muestra', (
      tester,
    ) async {
      final vm = _viewModel(
        FakeBranchesRepository(branches: [_centro, _campus]),
      );
      addTearDown(vm.close);
      await vm.load();

      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (_) async {},
          tileProvider: FailingTileProvider(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('locations_map_offline')), findsOneWidget);
      await _expandSheet(tester);
      expect(find.byKey(const Key('location_row_10')), findsOneWidget);
      expect(find.byKey(const Key('location_row_11')), findsOneWidget);
    });

    testWidgets('modo oscuro atenúa las teselas con ColorFiltered', (
      tester,
    ) async {
      final vm = _viewModel(FakeBranchesRepository(branches: [_centro]));
      addTearDown(vm.close);
      await vm.load();

      await tester.pumpWidget(
        _app(viewModel: vm, onChoose: (_) async {}, theme: AppTheme.dark),
      );
      await tester.pumpAndSettle();

      expect(
        find.ancestor(
          of: find.byType(TileLayer),
          matching: find.byType(ColorFiltered),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'Cómo llegar intenta geo: en Android con alternativa web de Google Maps',
      (tester) async {
        final vm = _viewModel(FakeBranchesRepository(branches: [_centro]));
        addTearDown(vm.close);
        await vm.load();

        final attempts = <Uri>[];
        await tester.pumpWidget(
          _app(
            viewModel: vm,
            onChoose: (_) async {},
            platform: TargetPlatform.android,
            launchUri: (uri) async {
              attempts.add(uri);
              return uri.scheme == 'https';
            },
          ),
        );
        await tester.pumpAndSettle();

        await _expandSheet(tester);
        await tester.tap(find.byKey(const Key('location_directions_10')));
        await tester.pumpAndSettle();

        expect(attempts, hasLength(2));
        expect(attempts[0].scheme, 'geo');
        expect(attempts[0].toString(), contains('-0.8462,-80.1652'));
        expect(
          attempts[1].toString(),
          'https://www.google.com/maps/dir/?api=1&destination=-0.8462%2C-80.1652',
        );
      },
    );
  });

  group('reseñas de Google (RF-88)', () {
    testWidgets('el botón aparece solo con id y abre Google fuera de la app', (
      tester,
    ) async {
      final vm = _viewModel(
        FakeBranchesRepository(branches: [_centroResenas, _parrilla]),
      );
      addTearDown(vm.close);
      await vm.load();
      final opened = <Uri>[];
      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (_) async {},
          launchUri: (uri) async {
            opened.add(uri);
            return true;
          },
        ),
      );
      await tester.pumpAndSettle();
      await _expandSheet(tester);

      expect(find.byKey(const Key('location_reviews_10')), findsOneWidget);
      expect(find.byKey(const Key('location_reviews_13')), findsNothing);
      expect(find.text('Ver reseñas en Google'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('location_reviews_10'))).height,
        greaterThanOrEqualTo(48),
      );

      await tester.ensureVisible(find.byKey(const Key('location_reviews_10')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('location_reviews_10')));
      await tester.pumpAndSettle();
      expect(opened.single.queryParameters['query_place_id'], 'ChIJcentro');
    });

    testWidgets('la tarjeta flotante también lo ofrece solo con id', (
      tester,
    ) async {
      final opened = <Uri>[];
      Future<void> open(Branch branch) async {
        final vm = _viewModel(
          FakeBranchesRepository(branches: [branch]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();
        await tester.pumpWidget(
          _app(
            viewModel: vm,
            onChoose: (_) async {},
            launchUri: (uri) async {
              opened.add(uri);
              return true;
            },
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('location_pin_10')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('location_floating_card')), findsOneWidget);
      }

      await open(_centro);
      expect(
        find.byKey(const Key('location_floating_reviews_10')),
        findsNothing,
      );

      await open(_centroResenas);
      await tester.tap(find.byKey(const Key('location_floating_reviews_10')));
      await tester.pumpAndSettle();
      expect(opened, hasLength(1));
      expect(opened.single.host, 'www.google.com');
    });

    testWidgets('si no se puede abrir Google avisa', (tester) async {
      final vm = _viewModel(FakeBranchesRepository(branches: [_centroResenas]));
      addTearDown(vm.close);
      await vm.load();
      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (_) async {},
          launchUri: (_) async => false,
        ),
      );
      await tester.pumpAndSettle();
      await _expandSheet(tester);
      await tester.tap(find.byKey(const Key('location_reviews_10')));
      await tester.pumpAndSettle();
      expect(find.text('No se pudo abrir Google.'), findsOneWidget);
    });
  });

  group('openBranchDirections', () {
    test('en iOS usa directamente la URL web de Google Maps', () async {
      final opened = <Uri>[];
      final ok = await openBranchDirections(
        _centro,
        platform: TargetPlatform.iOS,
        launch: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      expect(ok, isTrue);
      expect(
        opened.single.toString(),
        'https://www.google.com/maps/dir/?api=1&destination=-0.8462%2C-80.1652',
      );
    });

    test('sin coordenadas busca por nombre y dirección', () {
      expect(
        directionsFallbackUri(_cafeteria).toString(),
        contains('Cafeter%C3%ADa+Central'),
      );
      expect(directionsAndroidGeoUri(_cafeteria).scheme, 'geo');
    });
  });

  group('nota, cocina y recomendados', () {
    final rated = Branch(
      id: 10,
      nombre: 'Centro',
      direccion: 'Calle Bolívar 123',
      restauranteId: 1,
      restauranteNombre: 'Sabor Politécnico',
      abierta: true,
      latitud: -0.8462,
      longitud: -80.1652,
      horario: _centroSchedule,
      cuisineTags: const ['mariscos', 'marciana', 'pizza'],
      ratingAverage: 4.6,
      ratingCount: 32,
    );

    LocationsViewModel Function() withRecommendations(
      FakeBranchesRepository repo,
    ) =>
        () => LocationsViewModel(
          recommend: RecommendBranchesUseCase(repo),
          debounce: const Duration(milliseconds: 400),
        );

    testWidgets('la lista muestra «4,6 ★ (32)» con semántica y las cocinas '
        'conocidas', (tester) async {
      final semantics = tester.ensureSemantics();
      final vm = _viewModel(FakeBranchesRepository(branches: [rated, _campus]));
      addTearDown(vm.close);
      await vm.load();
      await tester.pumpWidget(_app(viewModel: vm, onChoose: (_) async {}));
      await tester.pumpAndSettle();
      await _expandSheet(tester);

      expect(find.text('4,6 ★ (32)'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const Key('branch_rating_10'))).label,
        contains('4,6 de 5 estrellas, 32 calificaciones'),
      );
      expect(find.text('Mariscos · Pizza'), findsOneWidget);
      // Sin calificaciones no hay nota.
      expect(find.byKey(const Key('branch_rating_11')), findsNothing);
      semantics.dispose();
    });

    testWidgets('la tarjeta flotante también muestra la nota', (tester) async {
      final vm = _viewModel(FakeBranchesRepository(branches: [rated]));
      addTearDown(vm.close);
      await vm.load();
      await tester.pumpWidget(_app(viewModel: vm, onChoose: (_) async {}));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('location_marker_10')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('location_floating_card')),
          matching: find.text('4,6 ★ (32)'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('al buscar muestra «Recomendados para» con hasta 3 tarjetas y '
        'Elegir reutiliza la acción', (tester) async {
      final repo = FakeBranchesRepository(
        branches: [rated, _campus],
        recommendations: [
          BranchRecommendation(
            branch: rated,
            score: 9,
            distanceKm: 1.2,
            matches: const ['Etiqueta: Mariscos', 'Producto: Ceviche'],
          ),
          BranchRecommendation(branch: _campus, score: 3),
        ],
      );
      final vm = _viewModel(repo);
      addTearDown(vm.close);
      await vm.load();
      final chosen = <int>[];
      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (b) async => chosen.add(b.id),
          createLocations: withRecommendations(repo),
        ),
      );
      await tester.pumpAndSettle();
      await _expandSheet(tester);

      expect(find.byKey(const Key('recommendations_section')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('locations_search_field')),
        'ceviche',
      );
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(find.text('Recomendados para «ceviche»'), findsOneWidget);
      expect(find.byKey(const Key('recommendation_10')), findsOneWidget);
      expect(find.text('Etiqueta: Mariscos'), findsOneWidget);
      expect(find.text('Producto: Ceviche'), findsNothing);
      expect(find.text('a 1,2 km'), findsOneWidget);

      await tester.tap(find.byKey(const Key('recommendation_choose_10')));
      await tester.pump();
      expect(chosen, [10]);
    });

    testWidgets('sin resultados o con error no muestra la sección y el filtro '
        'local sigue', (tester) async {
      final repo = FakeBranchesRepository(
        branches: [rated, _campus],
        recommendFailure: const NetworkFailure('sin red'),
      );
      final vm = _viewModel(repo);
      addTearDown(vm.close);
      await vm.load();
      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (_) async {},
          createLocations: withRecommendations(repo),
        ),
      );
      await tester.pumpAndSettle();
      await _expandSheet(tester);

      await tester.enterText(
        find.byKey(const Key('locations_search_field')),
        'campus',
      );
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(repo.recommendCalls, hasLength(1));
      expect(find.byKey(const Key('recommendations_section')), findsNothing);
      expect(find.byKey(const Key('location_row_11')), findsOneWidget);
      expect(find.byKey(const Key('location_row_10')), findsNothing);
    });

    testWidgets('con un solo carácter no consulta', (tester) async {
      final repo = FakeBranchesRepository(branches: [rated]);
      final vm = _viewModel(repo);
      addTearDown(vm.close);
      await vm.load();
      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (_) async {},
          createLocations: withRecommendations(repo),
        ),
      );
      await tester.pumpAndSettle();
      await _expandSheet(tester);
      await tester.enterText(
        find.byKey(const Key('locations_search_field')),
        'c',
      );
      await tester.pump(const Duration(milliseconds: 450));
      expect(repo.recommendCalls, isEmpty);
    });
  });
}
