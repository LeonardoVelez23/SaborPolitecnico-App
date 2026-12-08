import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/data/datasources/branches_remote_datasource.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_recommendation_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/recommend_branches_usecase.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_labels.dart';
import 'package:sabor_politecnico/l10n/app_localizations_en.dart';
import 'package:sabor_politecnico/l10n/app_localizations_es.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/branch_fixtures.dart';
import '../../helpers/stub_adapter.dart';

Map<String, dynamic> _json({Map<String, dynamic> extra = const {}}) => {
  'id': 3,
  'nombre': 'Malecón',
  'direccion': 'Av. 4',
  'abierta': true,
  'restaurante': {'id': 9, 'nombre': 'Mar y Sol'},
  ...extra,
};

BranchRecommendation _rec(int id, {String match = 'Etiqueta: Mariscos'}) =>
    BranchRecommendation(
      branch: principal,
      score: 1.5 + id,
      distanceKm: 1.2,
      matches: [match],
    );

void main() {
  group('BranchModel: calificación y cocina', () {
    test('lee etiquetas, promedio y total', () {
      final branch = BranchModel.fromJson(
        _json(
          extra: {
            'etiquetas_cocina': ['mariscos', 'pizza'],
            'calificacion_promedio': 4.6,
            'calificaciones_total': 32,
          },
        ),
      );
      expect(branch.cuisineTags, ['mariscos', 'pizza']);
      expect(branch.ratingAverage, 4.6);
      expect(branch.ratingCount, 32);
      expect(branch.hasRating, isTrue);
    });

    test('si faltan: lista vacía, null y 0', () {
      final branch = BranchModel.fromJson(_json());
      expect(branch.cuisineTags, isEmpty);
      expect(branch.ratingAverage, isNull);
      expect(branch.ratingCount, 0);
      expect(branch.hasRating, isFalse);
    });

    test('valores inválidos se toman como ausentes', () {
      final branch = BranchModel.fromJson(
        _json(
          extra: {
            'etiquetas_cocina': ['pizza', 3, ''],
            'calificacion_promedio': 9,
            'calificaciones_total': -2,
          },
        ),
      );
      expect(branch.cuisineTags, ['pizza']);
      expect(branch.ratingAverage, isNull);
      expect(branch.ratingCount, 0);
    });
  });

  group('BranchRecommendationModel', () {
    test('lee puntaje, distancia y coincidencias', () {
      final rec = BranchRecommendationModel.fromJson(
        _json(
          extra: {
            'puntaje': 7.5,
            'distancia_km': 2.3,
            'coincidencias': ['Etiqueta: Mariscos', 'Producto: Ceviche'],
          },
        ),
      );
      expect(rec.branch.id, 3);
      expect(rec.score, 7.5);
      expect(rec.distanceKm, 2.3);
      expect(rec.matches, ['Etiqueta: Mariscos', 'Producto: Ceviche']);
    });

    test('distancia null y sin coincidencias', () {
      final rec = BranchRecommendationModel.fromJson(
        _json(extra: {'puntaje': 1, 'distancia_km': null}),
      );
      expect(rec.distanceKm, isNull);
      expect(rec.matches, isEmpty);
    });

    test('una respuesta que no es lista es inválida', () {
      expect(
        () => BranchRecommendationModel.listFromJson({'a': 1}),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('datasource', () {
    test('pide sucursales/recomendadas sin token, con q y ubicación', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': [
            _json(extra: {'puntaje': 3, 'distancia_km': 1.0}),
          ],
        },
      );
      final result = await BranchesRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).recommendBranches('ceviche', location: const GeoPoint(-0.8, -80.1));
      final request = adapter.lastRequest!;
      expect(request.path, 'sucursales/recomendadas');
      expect(request.queryParameters, {
        'q': 'ceviche',
        'lat': -0.8,
        'lng': -80.1,
      });
      expect(request.headers.containsKey('Authorization'), isFalse);
      expect(result.single.branch.id, 3);
    });

    test('sin ubicación no envía lat ni lng', () async {
      final adapter = StubAdapter(body: {'success': true, 'data': <Object>[]});
      await BranchesRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).recommendBranches('pizza');
      expect(adapter.lastRequest!.queryParameters, {'q': 'pizza'});
    });
  });

  group('RecommendBranchesUseCase', () {
    test('no consulta con menos de 2 caracteres', () async {
      final repo = FakeBranchesRepository();
      final result = await RecommendBranchesUseCase(repo)(' a ');
      expect((result as Success<List<BranchRecommendation>>).value, isEmpty);
      expect(repo.recommendCalls, isEmpty);
    });

    test('recorta espacios y a 60 caracteres y reenvía la ubicación', () async {
      final repo = FakeBranchesRepository(recommendations: [_rec(1)]);
      const point = GeoPoint(1, 2);
      final result = await RecommendBranchesUseCase(repo)(
        '  ${'a' * 80}  ',
        location: point,
      );
      expect(repo.recommendCalls.single.$1.length, 60);
      expect(repo.recommendCalls.single.$2, point);
      expect(
        (result as Success<List<BranchRecommendation>>).value,
        hasLength(1),
      );
    });

    test('propaga el fallo del repositorio', () async {
      final repo = FakeBranchesRepository(
        recommendFailure: const NetworkFailure('sin red'),
      );
      final result = await RecommendBranchesUseCase(repo)('ceviche');
      expect(result, isA<Failed<List<BranchRecommendation>>>());
    });
  });

  group('LocationsViewModel: recomendados', () {
    const debounce = Duration(milliseconds: 20);
    const wait = Duration(milliseconds: 80);

    LocationsViewModel build(FakeBranchesRepository repo) => LocationsViewModel(
      recommend: RecommendBranchesUseCase(repo),
      debounce: debounce,
    );

    test('espera el debounce y muestra como máximo 3', () async {
      final repo = FakeBranchesRepository(
        recommendations: [for (var i = 0; i < 5; i++) _rec(i)],
      );
      final vm = build(repo);
      addTearDown(vm.close);

      vm.setSearchQuery('mar', location: const GeoPoint(1, 2));
      expect(repo.recommendCalls, isEmpty);
      await Future<void>.delayed(wait);

      expect(repo.recommendCalls.single, ('mar', const GeoPoint(1, 2)));
      expect(vm.state.recommendations, hasLength(3));
      expect(vm.state.recommendationsQuery, 'mar');
    });

    test('teclear seguido consulta una sola vez con el último texto', () async {
      final repo = FakeBranchesRepository(recommendations: [_rec(1)]);
      final vm = build(repo);
      addTearDown(vm.close);

      vm.setSearchQuery('ma');
      vm.setSearchQuery('mar');
      vm.setSearchQuery('mari');
      await Future<void>.delayed(wait);

      expect(repo.recommendCalls.map((c) => c.$1), ['mari']);
    });

    test('una respuesta vieja no pisa a la nueva', () async {
      final repo = _SlowRepository();
      final vm = LocationsViewModel(
        recommend: RecommendBranchesUseCase(repo),
        debounce: Duration.zero,
      );
      addTearDown(vm.close);

      vm.setSearchQuery('uno');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      vm.setSearchQuery('dos');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      repo.complete('dos', [_rec(2)]);
      repo.complete('uno', [_rec(1), _rec(1)]);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(vm.state.recommendationsQuery, 'dos');
      expect(vm.state.recommendations, hasLength(1));
    });

    test('con menos de 2 caracteres borra y no consulta', () async {
      final repo = FakeBranchesRepository(recommendations: [_rec(1)]);
      final vm = build(repo);
      addTearDown(vm.close);

      vm.setSearchQuery('mar');
      await Future<void>.delayed(wait);
      expect(vm.state.recommendations, isNotEmpty);

      vm.setSearchQuery('m');
      await Future<void>.delayed(wait);
      expect(vm.state.recommendations, isEmpty);
      expect(repo.recommendCalls, hasLength(1));
    });

    test('un error de red es silencioso: sin recomendados', () async {
      final repo = FakeBranchesRepository(
        recommendFailure: const NetworkFailure('sin red'),
      );
      final vm = build(repo);
      addTearDown(vm.close);

      vm.setSearchQuery('mar');
      await Future<void>.delayed(wait);

      expect(vm.state.recommendations, isEmpty);
      expect(vm.state.searchQuery, 'mar');
    });

    test('quitar filtros cancela la consulta pendiente', () async {
      final repo = FakeBranchesRepository(recommendations: [_rec(1)]);
      final vm = build(repo);
      addTearDown(vm.close);

      vm.setSearchQuery('mar');
      vm.clearFilters();
      await Future<void>.delayed(wait);

      expect(repo.recommendCalls, isEmpty);
      expect(vm.state.searchQuery, '');
    });

    test('sin caso de uso solo filtra localmente', () async {
      final vm = LocationsViewModel();
      addTearDown(vm.close);
      vm.setSearchQuery('mar');
      expect(vm.state.searchQuery, 'mar');
      expect(vm.state.recommendations, isEmpty);
    });
  });

  group('etiquetas y nota', () {
    test('cocinas conocidas se traducen y las desconocidas se ocultan', () {
      final es = AppLocalizationsEs();
      final en = AppLocalizationsEn();
      expect(cuisineTagLabels(es, ['mariscos', 'marciana', 'comida_tipica']), [
        'Mariscos',
        'Comida típica',
      ]);
      expect(cuisineTagLabels(en, ['mariscos', 'x']), ['Seafood']);
    });

    test('nota con coma en español y punto en inglés', () {
      expect(branchRatingLabel(AppLocalizationsEs(), 4.6, 32), '4,6 ★ (32)');
      expect(branchRatingLabel(AppLocalizationsEn(), 4.6, 32), '4.6 ★ (32)');
      expect(
        branchRatingSemantics(AppLocalizationsEs(), 4.6, 32),
        '4,6 de 5 estrellas, 32 calificaciones',
      );
      expect(
        branchRatingSemantics(AppLocalizationsEs(), 5, 1),
        '5,0 de 5 estrellas, 1 calificación',
      );
    });
  });
}

/// Repositorio cuyas respuestas se liberan a mano, por texto.
class _SlowRepository extends FakeBranchesRepository {
  final _pending = <String, List<Completer<List<BranchRecommendation>>>>{};

  void complete(String query, List<BranchRecommendation> value) {
    for (final c in _pending[query] ?? const []) {
      c.complete(value);
    }
  }

  @override
  Future<Result<List<BranchRecommendation>>> recommendBranches(
    String query, {
    GeoPoint? location,
  }) async {
    final completer = Completer<List<BranchRecommendation>>();
    (_pending[query] ??= []).add(completer);
    return Success(await completer.future);
  }
}
