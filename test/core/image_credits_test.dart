import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/constants/image_credits.dart';

void main() {
  test('cada foto de producto tiene su crédito y viceversa', () {
    final archivos = Directory('assets/images/productos')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.webp'))
        .toSet();

    expect(ImageCredits.all.map((c) => c.$1).toSet(), archivos);
    expect(ImageCredits.all.every((c) => c.$2.isNotEmpty), isTrue);
  });

  test('los créditos aparecen en la página de licencias', () async {
    final entradas = await imageCreditLicenses().toList();

    expect(entradas, hasLength(ImageCredits.all.length));
    expect(entradas.first.packages, [ImageCredits.package]);
  });
}
