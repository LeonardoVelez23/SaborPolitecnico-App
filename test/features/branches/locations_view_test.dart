import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/nearest_branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/locations_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/open_directions.dart';

import '../../helpers/branch_fixtures.dart';
import '../../helpers/fake_tile_provider.dart';

const _phone = GeoPoint(-0.8460, -80.1650);

const _centro = Branch(
  id: 10,
  nombre: 'Centro',
  direccion: 'Calle Bolívar 123',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8462,
  longitud: -80.1652,
);

const _campus = Branch(
  id: 11,
  nombre: 'Campus',
  direccion: 'Campus ESPAM',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: false,
  latitud: -0.8270,
  longitud: -80.1860,
);

const _sinCoordenadas = Branch(
  id: 12,
  nombre: 'Sin mapa',
  direccion: 'Av. Los Estudiantes',
  restauranteId: 2,
  restauranteNombre: 'Cafetería Central',
  abierta: true,
);

class _FakeLocation implements LocationProvider {
  _FakeLocation([this.position]);

  final GeoPoint? position;

  @override
  Future<GeoPoint?> currentPosition() async => position;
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
  home: BlocProvider.value(
    value: viewModel,
    child: LocationsView(
      onChoose: onChoose,
      tileProvider: tileProvider ?? FakeTileProvider(),
      showMapTiles: showMapTiles,
      launchUri: launchUri ?? (_) async => true,
      platform: platform,
    ),
  ),
);

void main() {
  group('LocationsView', () {
    testWidgets(
      'muestra distancia, estado en texto, atribución OSM y resalta el más cercano',
      (tester) async {
        final vm = _viewModel(
          FakeBranchesRepository(branches: [_campus, _centro]),
          _FakeLocation(_phone),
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

        expect(find.widgetWithText(AppBar, 'Locales'), findsOneWidget);
        expect(find.text('Sabor Politécnico'), findsNWidgets(2));
        expect(find.text('Centro'), findsOneWidget);
        expect(find.text('Calle Bolívar 123'), findsOneWidget);
        expect(find.text('Campus'), findsOneWidget);
        expect(find.text('Campus ESPAM'), findsOneWidget);
        expect(find.text('Abierto'), findsOneWidget);
        expect(find.text('Cerrado'), findsOneWidget);
        expect(find.text('Más cercano'), findsOneWidget);
        expect(find.text('a 30 m'), findsOneWidget);
        expect(find.text('a 3,1 km'), findsOneWidget);
        expect(find.byKey(const Key('user_location_marker')), findsOneWidget);
        // El mapa centra en el más cercano (Centro) y registra ambos marcadores.
        expect(find.byKey(const Key('location_marker_10')), findsOneWidget);
        final allMarkerKeys = tester
            .widgetList<MarkerLayer>(find.byType(MarkerLayer))
            .expand((layer) => layer.markers)
            .map((m) => m.key)
            .toList();
        expect(allMarkerKeys, contains(const Key('location_marker_10')));
        expect(allMarkerKeys, contains(const Key('location_marker_11')));
        expect(find.text(MapConstants.attributionText), findsOneWidget);

        // El más cercano aparece antes en la lista.
        expect(
          tester.getTopLeft(find.text('Centro')).dy,
          lessThan(tester.getTopLeft(find.text('Campus')).dy),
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

        // Semántica resumida del mapa.
        final semantics = tester.widget<Semantics>(
          find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                w.properties.label == 'Mapa con 2 locales' &&
                w.excludeSemantics,
          ),
        );
        expect(semantics.properties.label, 'Mapa con 2 locales');
      },
    );

    testWidgets('sin permiso de ubicación muestra la lista sin distancias', (
      tester,
    ) async {
      final vm = _viewModel(
        FakeBranchesRepository(branches: [_campus, _centro]),
        _FakeLocation(null),
      );
      addTearDown(vm.close);
      await vm.load();

      await tester.pumpWidget(_app(viewModel: vm, onChoose: (_) async {}));
      await tester.pumpAndSettle();

      expect(find.text('Campus'), findsOneWidget);
      expect(find.text('Centro'), findsOneWidget);
      expect(find.text('Abierto'), findsOneWidget);
      expect(find.text('Cerrado'), findsOneWidget);
      expect(find.text('Más cercano'), findsNothing);
      expect(find.textContaining(' km'), findsNothing);
      expect(find.byKey(const Key('user_location_marker')), findsNothing);
      expect(find.byKey(const Key('location_marker_10')), findsOneWidget);
      expect(find.byKey(const Key('location_marker_11')), findsOneWidget);
    });

    testWidgets(
      'sucursal sin coordenadas aparece en la lista pero no en el mapa',
      (tester) async {
        final vm = _viewModel(
          FakeBranchesRepository(branches: [_centro, _sinCoordenadas]),
          _FakeLocation(_phone),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(_app(viewModel: vm, onChoose: (_) async {}));
        await tester.pumpAndSettle();

        expect(find.text('Cafetería Central'), findsOneWidget);
        expect(find.text('Sin mapa'), findsOneWidget);
        expect(find.text('Av. Los Estudiantes'), findsOneWidget);
        expect(find.byKey(const Key('location_marker_10')), findsOneWidget);
        expect(find.byKey(const Key('location_marker_12')), findsNothing);

        // Tocar una fila sin coordenadas resalta sin fallar.
        await tester.ensureVisible(find.byKey(const Key('location_row_12')));
        await tester.tap(find.byKey(const Key('location_row_12')));
        await tester.pumpAndSettle();
        expect(find.text('Sin mapa'), findsOneWidget);
      },
    );

    testWidgets('tocar Elegir llama a onChoose con la sucursal', (
      tester,
    ) async {
      final vm = _viewModel(
        FakeBranchesRepository(branches: [_centro, _campus]),
      );
      addTearDown(vm.close);
      await vm.load();

      final chosen = <int>[];
      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (branch) async => chosen.add(branch.id),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('location_choose_11')));
      await tester.tap(find.byKey(const Key('location_choose_11')));
      await tester.pumpAndSettle();

      expect(chosen, [11]);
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
              // Simula que geo: no tiene app disponible → cae a la web.
              return uri.scheme == 'https';
            },
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('location_directions_10')),
        );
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

    testWidgets('tocar fila y marcador funciona con reducir movimiento', (
      tester,
    ) async {
      final vm = _viewModel(
        FakeBranchesRepository(branches: [_centro, _campus]),
        _FakeLocation(_phone),
      );
      addTearDown(vm.close);
      await vm.load();

      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (_) async {},
          disableAnimations: true,
        ),
      );
      await tester.pumpAndSettle();

      // Inicialmente centrado en Centro (más cercano).
      expect(find.byKey(const Key('location_marker_10')), findsOneWidget);
      expect(find.byKey(const Key('location_marker_11')), findsNothing);

      // Tocar fila de Campus centra el mapa en Campus sin animar.
      await tester.ensureVisible(find.byKey(const Key('location_row_11')));
      await tester.tap(find.byKey(const Key('location_row_11')));
      await tester.pump();
      expect(find.byKey(const Key('location_marker_11')), findsOneWidget);

      // Tocar marcador de Campus resalta y desplaza a su fila.
      await tester.tap(find.byKey(const Key('location_marker_11')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('location_row_11')), findsOneWidget);
    });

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

      // Reintentar con lista vacía muestra estado vacío.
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
      expect(find.text('Centro'), findsOneWidget);
      expect(find.text('Campus'), findsOneWidget);
    });

    testWidgets('modo oscuro atenúa las teselas con ColorFiltered', (
      tester,
    ) async {
      final vm = _viewModel(FakeBranchesRepository(branches: [_centro]));
      addTearDown(vm.close);
      await vm.load();

      await tester.pumpWidget(
        _app(
          viewModel: vm,
          onChoose: (_) async {},
          theme: AppTheme.dark,
        ),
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

    testWidgets('letra grande ×2 en teléfono pequeño sin desbordes y mapa compacto', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 568);

      final vm = _viewModel(
        FakeBranchesRepository(branches: [_centro, _campus, _sinCoordenadas]),
        _FakeLocation(_phone),
      );
      addTearDown(vm.close);
      await vm.load();

      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await tester.pumpWidget(
          _app(
            viewModel: vm,
            onChoose: (_) async {},
            textScale: 2.0,
          ),
        );
        await tester.pumpAndSettle();

        final mapBox = tester.getSize(
          find.byKey(const Key('locations_map_box')),
        );
        expect(mapBox.height, lessThanOrEqualTo(200));
        expect(find.text('Centro'), findsOneWidget);
      } finally {
        FlutterError.onError = previous;
      }
      expect(errors, isEmpty);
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
        directionsFallbackUri(_sinCoordenadas).toString(),
        contains('Cafeter%C3%ADa+Central'),
      );
      expect(directionsAndroidGeoUri(_sinCoordenadas).scheme, 'geo');
    });
  });
}
