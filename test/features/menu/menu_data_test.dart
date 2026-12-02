import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/menu/data/datasources/menu_remote_datasource.dart';
import 'package:sabor_politecnico/features/menu/data/models/menu_models.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

void main() {
  test('ProductModel lee un producto real de GET /productos', () {
    final p = ProductModel.fromJson({
      'id': 4,
      'codigo': 'ALM-001',
      'nombre': 'Bandeja paisa',
      'descripcion': '  ',
      'precio': 4.5,
      'cantidad_disponible': 12,
      'estado': 'disponible',
      'categoria_id': 1,
      'imagen_codigo': 'bandeja_paisa',
      'categoria': {'id': 1, 'nombre': 'Almuerzos'},
      'createdAt': '2026-11-12T00:00:00.000Z',
    });

    expect(p.nombre, 'Bandeja paisa');
    expect(p.descripcion, isNull);
    expect(p.precio, 4.5);
    expect(p.stock, 12);
    expect(p.canOrder, isTrue);
    expect(p.categoriaNombre, 'Almuerzos');
    expect(p.imagenCodigo, 'bandeja_paisa');
    expect(p.imageUrl, isNull);
  });

  test('ProductModel lee imagen_url y tolera valores ausentes o inválidos', () {
    const url =
        'https://demo.supabase.co/storage/v1/object/public/productos/p4.webp';
    final conUrl = ProductModel.fromJson({
      'id': 4,
      'nombre': 'Bandeja paisa',
      'precio': 4.5,
      'cantidad_disponible': 12,
      'estado': 'disponible',
      'categoria_id': 1,
      'imagen_codigo': 'bandeja_paisa',
      'imagen_url': '  $url  ',
    });
    expect(conUrl.imageUrl, url);

    for (final invalid in [null, '', '   ', 123, 'ftp://x/a.png', '/rel.png']) {
      final p = ProductModel.fromJson({
        'id': 4,
        'nombre': 'Bandeja paisa',
        'precio': 4.5,
        'cantidad_disponible': 12,
        'estado': 'disponible',
        'categoria_id': 1,
        'imagen_url': invalid,
      });
      expect(p.imageUrl, isNull, reason: 'valor inválido: $invalid');
    }
  });

  test('tolera el precio como texto y el estado "no disponible"', () {
    final p = ProductModel.fromJson({
      'id': 1,
      'nombre': 'Jugo',
      'precio': '1.25',
      'cantidad_disponible': 0,
      'estado': 'no disponible',
      'categoria_id': 2,
    });

    expect(p.precio, 1.25);
    expect(p.disponible, isFalse);
    expect(p.canOrder, isFalse);
  });

  test('el datasource pide las categorías de la sucursal sin token', () async {
    final adapter = StubAdapter(
      body: {
        'success': true,
        'data': [
          {'id': 1, 'nombre': 'Almuerzos'},
        ],
      },
    );

    final categories = await MenuRemoteDataSourceImpl(
      apiClientWith(adapter),
    ).getCategories(3);

    expect(categories.single.nombre, 'Almuerzos');
    expect(adapter.lastRequest!.path, 'categorias');
    expect(adapter.lastRequest!.queryParameters, {'sucursal_id': 3});
    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
  });
}
