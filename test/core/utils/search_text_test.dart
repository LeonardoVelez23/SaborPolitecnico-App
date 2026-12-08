import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/utils/search_text.dart';

void main() {
  group('normalizeSearchText', () {
    test('quita tildes, diéresis, eñe, mayúsculas y espacios exteriores', () {
      expect(
        normalizeSearchText('  CAFÉ con Cañón y Pingüino  '),
        'cafe con canon y pinguino',
      );
      expect(normalizeSearchText('ÁÉÍÓÚÜÑ'), 'aeiouun');
      expect(normalizeSearchText('   '), '');
    });
  });
}
