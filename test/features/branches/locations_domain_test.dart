import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/locations_filter.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/marker_clusterer.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/travel_time.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_labels.dart';
import 'package:sabor_politecnico/l10n/app_localizations_en.dart';
import 'package:sabor_politecnico/l10n/app_localizations_es.dart';

const _bOpenFar = Branch(
  id: 1,
  nombre: 'Campus',
  direccion: 'Campus ESPAM',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8270,
  longitud: -80.1860,
);

const _bOpenNear = Branch(
  id: 2,
  nombre: 'Centro',
  direccion: 'Calle Bolívar 123',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8462,
  longitud: -80.1652,
);

const _bClosedClosest = Branch(
  id: 3,
  nombre: 'Parque',
  direccion: 'Av. 10 de Agosto',
  restauranteId: 2,
  restauranteNombre: 'Cafetería Central',
  abierta: false,
  latitud: -0.8461,
  longitud: -80.1651,
);

const _bOpenAlpha = Branch(
  id: 4,
  nombre: 'Principal',
  direccion: 'Calle Sucre',
  restauranteId: 3,
  restauranteNombre: 'Asadero El Fogón',
  abierta: true,
);

void main() {
  final es = AppLocalizationsEs();
  final en = AppLocalizationsEn();

  group('estimateTravelTime (tiempo estimado aproximado)', () {
    test('calcula a pie (5 km/h) y en auto (30 km/h) sobre distancia × 1,3', () {
      // 500 m × 1.3 = 650 m -> a pie: 650 / 83.333 = 7.8 -> 8 min; auto: 1.3 -> 1 min
      final near = estimateTravelTime(500);
      expect(near.walkingMinutes, 8);
      expect(near.drivingMinutes, 1);
      final nearLabelsEs = travelTimeLabels(es, near);
      expect(nearLabelsEs.walk, '≈ 8 min a pie');
      expect(nearLabelsEs.drive, '≈ 1 min en auto');

      // 1000 m × 1.3 = 1300 m -> a pie: 16 min; auto: 1300 / 500 = 2.6 -> 3 min
      final oneKm = estimateTravelTime(1000);
      expect(oneKm.walkingMinutes, 16);
      expect(oneKm.drivingMinutes, 3);
      expect(travelTimeLabels(es, oneKm).drive, '≈ 3 min en auto');
      expect(travelTimeLabels(en, oneKm).walk, '≈ 16 min walk');
      expect(travelTimeLabels(en, oneKm).drive, '≈ 3 min drive');
    });

    test('muestra a pie hasta 3 km y solo en auto por encima de 3 km', () {
      final atLimit = estimateTravelTime(3000);
      expect(atLimit.walkingMinutes, isNotNull);
      expect(travelTimeParts(es, 3000), hasLength(2));

      final overLimit = estimateTravelTime(3001);
      expect(overLimit.walkingMinutes, isNull);
      expect(overLimit.drivingMinutes, 8);
      expect(travelTimeParts(es, 3001), ['≈ 8 min en auto']);
    });

    test('distancia mínima redondea a al menos 1 min y largas usan horas', () {
      final zero = estimateTravelTime(0);
      expect(zero.walkingMinutes, 1);
      expect(zero.drivingMinutes, 1);

      // 30 km × 1.3 = 39 km -> 78 min = 1 h 18 min
      final far = estimateTravelTime(30000);
      expect(far.walkingMinutes, isNull);
      expect(far.drivingMinutes, 78);
      expect(travelTimeLabels(es, far).drive, '≈ 1 h 18 min en auto');
      expect(travelTimeLabels(en, far).drive, '≈ 1 h 18 min drive');
    });
  });

  group('filterAndSortLocations (orden y filtros)', () {
    test('ordena primero los abiertos y luego por distancia', () {
      final sorted = filterAndSortLocations(
        [_bClosedClosest, _bOpenFar, _bOpenAlpha, _bOpenNear],
        distances: const {3: 10, 2: 200, 1: 3100},
      );
      expect(sorted.map((b) => b.id).toList(), [2, 1, 4, 3]);
    });

    test('sin ubicación ordena primero los abiertos y luego por nombre', () {
      final sorted = filterAndSortLocations([
        _bClosedClosest,
        _bOpenFar,
        _bOpenNear,
        _bOpenAlpha,
      ]);
      // Abiertos alfabéticamente: Asadero El Fogón, Sabor Politécnico Campus,
      // Sabor Politécnico Centro; luego cerrados: Cafetería Central Parque.
      expect(sorted.map((b) => b.id).toList(), [4, 1, 2, 3]);
    });

    test('filtra por abiertos ahora, restaurante y texto sin tildes', () {
      final branches = [_bOpenFar, _bOpenNear, _bClosedClosest, _bOpenAlpha];

      expect(
        filterAndSortLocations(branches, onlyOpen: true).map((b) => b.id),
        unorderedEquals([1, 2, 4]),
      );
      expect(
        filterAndSortLocations(branches, restaurantId: 1).map((b) => b.id),
        unorderedEquals([1, 2]),
      );
      // Búsqueda por dirección sin tilde ("bolivar" -> "Calle Bolívar 123")
      expect(
        filterAndSortLocations(
          branches,
          searchQuery: 'bolivar',
        ).map((b) => b.id),
        [2],
      );
      // Búsqueda por restaurante sin tilde ("fogon" -> "Asadero El Fogón")
      expect(
        filterAndSortLocations(branches, searchQuery: 'fogon').map((b) => b.id),
        [4],
      );
      // Búsqueda sin coincidencias
      expect(
        filterAndSortLocations(branches, searchQuery: 'inexistente'),
        isEmpty,
      );
    });

    test('distinctRestaurants devuelve restaurantes únicos ordenados', () {
      final options = distinctRestaurants([
        _bOpenFar,
        _bOpenNear,
        _bClosedClosest,
        _bOpenAlpha,
      ]);
      expect(options.map((r) => r.name).toList(), [
        'Asadero El Fogón',
        'Cafetería Central',
        'Sabor Politécnico',
      ]);
    });
  });

  group('etiquetas y agrupado por cuadrícula', () {
    test('truncateMapLabel corta a 18 caracteres con "…"', () {
      expect(truncateMapLabel('Centro'), 'Centro');
      expect(truncateMapLabel('123456789012345678'), '123456789012345678');
      final cut = truncateMapLabel('Restaurante Sabor Politécnico');
      expect(cut.length, lessThanOrEqualTo(18));
      expect(cut.endsWith('…'), isTrue);
    });

    test('clusterBranches agrupa al alejar y separa con zoom ≥ 15', () {
      final zoomedOut = clusterBranches([
        _bOpenFar,
        _bOpenNear,
        _bClosedClosest,
      ], zoom: 9);
      expect(zoomedOut, hasLength(1));
      expect(zoomedOut.single.isCluster, isTrue);
      expect(zoomedOut.single.count, 3);

      // Con zoom 15 no se agrupa ninguno.
      final zoomedIn = clusterBranches([
        _bOpenFar,
        _bOpenNear,
        _bClosedClosest,
      ], zoom: 15);
      expect(zoomedIn, hasLength(3));
      expect(zoomedIn.every((c) => !c.isCluster), isTrue);

      // Con 2 locales bien separados (3.1 km) a zoom 13.5 no se agrupan.
      final fewSeparated = clusterBranches([_bOpenFar, _bOpenNear], zoom: 13.5);
      expect(fewSeparated, hasLength(2));
      expect(fewSeparated.every((c) => !c.isCluster), isTrue);
    });
  });
}
