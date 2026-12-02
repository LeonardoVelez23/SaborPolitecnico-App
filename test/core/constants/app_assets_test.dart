import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';

void main() {
  group('AppAssets.producto', () {
    test('arma la ruta .webp desde el imagen_codigo', () {
      expect(
        AppAssets.producto('bandeja_paisa'),
        'assets/images/productos/bandeja_paisa.webp',
      );
    });

    test('ignora espacios alrededor', () {
      expect(
        AppAssets.producto(' nachos_supremos '),
        'assets/images/productos/nachos_supremos.webp',
      );
    });

    test('devuelve null sin código', () {
      expect(AppAssets.producto(null), isNull);
      expect(AppAssets.producto(''), isNull);
    });

    test('devuelve null con un código inválido', () {
      expect(AppAssets.producto('../logo/SP_logo'), isNull);
      expect(AppAssets.producto('Bandeja Paisa'), isNull);
      expect(AppAssets.producto('a' * 61), isNull);
    });
  });
}
