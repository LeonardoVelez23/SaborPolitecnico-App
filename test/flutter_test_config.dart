import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Los tests corren con el dispositivo en español (el idioma por defecto de
/// la app); los de inglés lo cambian con `platformDispatcher.localesTestValue`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .localesTestValue = const [
    Locale('es', 'EC'),
  ];
  await testMain();
}
