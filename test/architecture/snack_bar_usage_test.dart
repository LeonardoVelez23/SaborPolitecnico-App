import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Todos los avisos pasan por `shared/widgets/app_snack_bar.dart` (se cierran
/// solos a los 3 s). Nadie construye un `SnackBar(` ni llama a `showSnackBar`.
void main() {
  test('lib/ no crea SnackBar ni llama a showSnackBar fuera del helper', () {
    final forbidden = RegExp(r'(?<![A-Za-z])SnackBar\(|\.showSnackBar\(');
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.endsWith('shared/widgets/app_snack_bar.dart')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (forbidden.hasMatch(lines[i])) {
          offenders.add('${file.path}:${i + 1}');
        }
      }
    }
    expect(offenders, isEmpty, reason: 'Usa showAppSnackBar: $offenders');
  });
}
