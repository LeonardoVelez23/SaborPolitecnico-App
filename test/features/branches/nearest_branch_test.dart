import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/nearest_branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/branches_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_distance.dart';
import 'package:sabor_politecnico/l10n/app_localizations_en.dart';
import 'package:sabor_politecnico/l10n/app_localizations_es.dart';

import '../../helpers/branch_fixtures.dart';

/// Calceta (Manabí): el teléfono está junto a "Centro".
const _phone = GeoPoint(-0.8460, -80.1650);

const _centro = Branch(
  id: 10,
  nombre: 'Centro',
  direccion: 'Calle Bolívar',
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
  abierta: true,
  latitud: -0.8270,
  longitud: -80.1860,
);

/// Sin coordenadas.
const _sinUbicacion = Branch(
  id: 12,
  nombre: 'Sin ubicación',
  direccion: 'Calle 1',
  restauranteId: 2,
  restauranteNombre: 'Cafetería',
  abierta: true,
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

  /// Lecturas que emite [refinedPositions].
  final refined = StreamController<GeoPoint>.broadcast();

  @override
  Stream<GeoPoint> refinedPositions() => refined.stream;
}

BranchViewModel _viewModel(
  FakeBranchesRepository repository,
  LocationProvider location,
) => BranchViewModel(
  LoadBranchesUseCase(repository),
  SaveBranchUseCase(repository),
  LocateBranchesUseCase(location),
);

void main() {
  group('distancia (haversine)', () {
    test('es cero en el mismo punto y simétrica', () {
      expect(distanceInMeters(_phone, _phone), 0);
      const quito = GeoPoint(-0.1807, -78.4678);
      expect(
        distanceInMeters(_phone, quito),
        closeTo(distanceInMeters(quito, _phone), 1e-6),
      );
    });

    test('coincide con distancias conocidas', () {
      // Un grado de latitud ≈ 111,2 km.
      expect(
        distanceInMeters(const GeoPoint(0, 0), const GeoPoint(1, 0)),
        closeTo(111195, 50),
      );
      // Quito–Guayaquil ≈ 270 km en línea recta.
      expect(
        distanceInMeters(
          const GeoPoint(-0.1807, -78.4678),
          const GeoPoint(-2.1710, -79.9224),
        ),
        closeTo(273000, 3000),
      );
    });

    test('la más cercana ignora las que no tienen coordenadas', () {
      final branches = [_sinUbicacion, _campus, _centro];
      final distances = distancesFrom(_phone, branches);

      expect(distances.keys, unorderedEquals([10, 11]));
      expect(nearestBranch(branches, distances), _centro);
      expect(nearestBranch(branches, const {}), isNull);
    });
  });

  group('BranchModel con coordenadas', () {
    Map<String, Object?> json(Object? lat, Object? lng) => {
      'id': 10,
      'nombre': 'Centro',
      'direccion': 'Calle Bolívar',
      'abierta': true,
      'latitud': lat,
      'longitud': lng,
      'restaurante': {'id': 1, 'nombre': 'Sabor Politécnico'},
    };

    test('lee números y decimales en texto', () {
      expect(BranchModel.fromJson(json(-0.8462, -80.1652)), _centro);
      expect(BranchModel.fromJson(json('-0.8462', '-80.1652')), _centro);
    });

    test('sin coordenadas o fuera de rango queda sin ubicación', () {
      for (final (lat, lng) in [
        (null, null),
        (-0.84, null),
        ('abc', -80.1),
        (95, -80.1),
        (-0.84, 200),
      ]) {
        expect(BranchModel.fromJson(json(lat, lng)).location, isNull);
      }
    });
  });

  group('LocateBranchesUseCase', () {
    test('sin sucursales con coordenadas no pide la ubicación', () async {
      final location = _FakeLocation(_phone);
      final useCase = LocateBranchesUseCase(location);

      expect(await useCase([principal, norte]), isNull);
      expect(location.calls, 0);
    });

    test(
      'con al menos una sucursal ubicada devuelve posición y distancias',
      () async {
        final location = _FakeLocation(_phone);
        final useCase = LocateBranchesUseCase(location);

        final result = await useCase([_centro, _sinUbicacion]);
        expect(result, isNotNull);
        expect(result!.position, _phone);
        expect(result.distances.keys, [10]);
        expect(location.calls, 1);
      },
    );

    test('sin permiso o sin señal no hay distancias', () async {
      final location = _FakeLocation();

      expect(await LocateBranchesUseCase(location)([_centro, _campus]), isNull);
      expect(location.calls, 1);
    });
  });

  group('BranchViewModel con ubicación', () {
    test('al iniciar la sesión elige y guarda la más cercana', () async {
      final repository = FakeBranchesRepository(
        branches: [_campus, _centro, _sinUbicacion],
        savedId: 11,
      );
      final viewModel = _viewModel(repository, _FakeLocation(_phone));
      addTearDown(viewModel.close);

      await viewModel.load();

      expect(viewModel.state.selected, _centro);
      expect(viewModel.state.nearestAssigned, _centro);
      expect(viewModel.state.userLocation, _phone);
      expect(viewModel.state.nearest, _centro);
      expect(repository.savedId, 10);
      expect(viewModel.state.distances.keys, unorderedEquals([10, 11]));
    });

    test('sin permiso conserva la última usada y no avisa', () async {
      final repository = FakeBranchesRepository(
        branches: [_campus, _centro],
        savedId: 11,
      );
      final viewModel = _viewModel(repository, _FakeLocation());
      addTearDown(viewModel.close);

      await viewModel.load();

      expect(viewModel.state.selected, _campus);
      expect(viewModel.state.nearestAssigned, isNull);
      expect(viewModel.state.distances, isEmpty);
      expect(repository.savedId, 11);
    });

    test('sin coordenadas: comportamiento de siempre', () async {
      final location = _FakeLocation(_phone);
      final repository = FakeBranchesRepository(branches: [principal, norte]);
      final viewModel = _viewModel(repository, location);
      addTearDown(viewModel.close);

      await viewModel.load();

      expect(viewModel.state.selected, isNull);
      expect(location.calls, 0);
    });

    test('al recargar no vuelve a preguntar ni a reasignar', () async {
      final location = _FakeLocation(_phone);
      final repository = FakeBranchesRepository(branches: [_campus, _centro]);
      final viewModel = _viewModel(repository, location);
      addTearDown(viewModel.close);
      await viewModel.load();
      await viewModel.select(_campus);

      await viewModel.load();

      expect(location.calls, 1);
      expect(viewModel.state.selected, _campus);
      expect(viewModel.state.distances, isNotEmpty);
    });

    group('lectura precisa', () {
      const nearCampus = GeoPoint(-0.8272, -80.1858);

      test(
        'recalcula distancias y cambia la elegida sola, sin re-avisar',
        () async {
          final location = _FakeLocation(_phone);
          final repository = FakeBranchesRepository(
            branches: [_campus, _centro],
          );
          final viewModel = _viewModel(repository, location);
          addTearDown(viewModel.close);
          await viewModel.load();
          final before = viewModel.state.distances[11]!;

          location.refined.add(nearCampus);
          await Future<void>.delayed(Duration.zero);

          expect(viewModel.state.userLocation, nearCampus);
          expect(viewModel.state.distances[11]!, lessThan(before));
          expect(viewModel.state.selected, _campus);
          expect(repository.savedId, 11);
          // No se vuelve a anunciar «la más cercana».
          expect(viewModel.state.nearestAssigned, _centro);
        },
      );

      test('no cambia una sucursal elegida a mano', () async {
        final location = _FakeLocation(_phone);
        final repository = FakeBranchesRepository(branches: [_campus, _centro]);
        final viewModel = _viewModel(repository, location);
        addTearDown(viewModel.close);
        await viewModel.load();
        await viewModel.select(_centro);
        await viewModel.select(_centro);

        location.refined.add(nearCampus);
        await Future<void>.delayed(Duration.zero);

        expect(viewModel.state.selected, _centro);
        expect(viewModel.state.userLocation, nearCampus);
        expect(viewModel.state.nearest, _campus);
      });

      test('no cambia la que impone el carrito', () async {
        final location = _FakeLocation(_phone);
        final repository = FakeBranchesRepository(branches: [_campus, _centro]);
        final viewModel = _viewModel(repository, location);
        addTearDown(viewModel.close);
        await viewModel.load();

        await viewModel.selectById(10);
        location.refined.add(nearCampus);
        await Future<void>.delayed(Duration.zero);

        expect(viewModel.state.selected, _centro);
      });
    });
  });

  group('distancia en la lista', () {
    test('metros redondeados y kilómetros con la coma del idioma', () {
      final es = AppLocalizationsEs();
      final en = AppLocalizationsEn();

      expect(branchDistanceLabel(es, 347), 'a 350 m');
      expect(branchDistanceLabel(es, 3), 'a 10 m');
      expect(branchDistanceLabel(es, 1234), 'a 1,2 km');
      expect(branchDistanceLabel(en, 1234), '1.2 km away');
      expect(branchDistanceLabel(es, 250000), 'a 250 km');
    });

    testWidgets('ordena por cercanía y muestra la distancia', (tester) async {
      // A 30 m de Centro y unos 3,1 km de Campus.
      final viewModel = _viewModel(
        FakeBranchesRepository(branches: [_campus, _sinUbicacion, _centro]),
        _FakeLocation(_phone),
      );
      addTearDown(viewModel.close);
      await viewModel.load();
      expect(viewModel.state.status, BranchStatus.ready);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: BlocProvider.value(
            value: viewModel,
            child: BranchesView(onSelected: (_) {}),
          ),
        ),
      );

      expect(find.text('a 30 m'), findsOneWidget);
      expect(find.text('a 3,1 km'), findsOneWidget);
      final centro = tester.getTopLeft(find.text('Centro')).dy;
      final campus = tester.getTopLeft(find.text('Campus')).dy;
      final sinUbicacion = tester.getTopLeft(find.text('Sin ubicación')).dy;
      expect(centro, lessThan(campus));
      // El restaurante sin distancias va después.
      expect(campus, lessThan(sinUbicacion));
    });
  });
}
