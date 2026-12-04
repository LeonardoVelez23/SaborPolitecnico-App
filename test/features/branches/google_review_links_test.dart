import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/google_review_links.dart';

const _branch = Branch(
  id: 1,
  nombre: 'Principal',
  direccion: 'Av. 1',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  googlePlaceId: 'ChIJabc_123-X',
);

void main() {
  group('enlaces de reseñas de Google (RF-88)', () {
    test('ver reseñas busca el local con su id', () {
      final url = googleReviewsViewUri(_branch)!;
      expect(url.host, 'www.google.com');
      expect(url.path, '/maps/search/');
      expect(url.queryParameters, {
        'api': '1',
        'query': 'Sabor Politécnico Principal',
        'query_place_id': 'ChIJabc_123-X',
      });
      expect(
        url.toString(),
        contains('query=Sabor+Polit%C3%A9cnico+Principal'),
      );
    });

    test('escribir reseña usa writereview con el id', () {
      expect(
        googleReviewWriteUri('ChIJabc_123-X').toString(),
        'https://search.google.com/local/writereview?placeid=ChIJabc_123-X',
      );
    });

    test('sin id (nulo o vacío) no hay enlace', () {
      const sinId = Branch(
        id: 2,
        nombre: 'N',
        direccion: 'D',
        restauranteId: 1,
        restauranteNombre: 'R',
        abierta: true,
      );
      expect(googleReviewsViewUri(sinId), isNull);
      expect(googleReviewWriteUri(null), isNull);
      expect(googleReviewWriteUri(''), isNull);
      expect(googleReviewWriteUri('   '), isNull);
    });

    test('el modelo lee google_place_id y lo toma como nulo si falta', () {
      Map<String, dynamic> json(Object? id) => {
        'id': 1,
        'nombre': 'P',
        'direccion': 'D',
        'abierta': true,
        'google_place_id': id,
        'restaurante': {'id': 1, 'nombre': 'R'},
      };
      expect(BranchModel.fromJson(json('ChIJx')).googlePlaceId, 'ChIJx');
      expect(BranchModel.fromJson(json(null)).googlePlaceId, isNull);
      expect(BranchModel.fromJson(json('')).googlePlaceId, isNull);
    });
  });
}
