import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

import '../helpers/biometric_fakes.dart';
import '../helpers/fake_token_storage.dart';

void main() {
  test('cada tema lleva su paleta', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.extension<AppPalette>(), AppPalette.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.extension<AppPalette>(), AppPalette.dark);
    expect(AppTheme.dark.colorScheme.primary, AppPalette.dark.accent);
  });

  group('la app sigue el modo del sistema', () {
    tearDown(sl.reset);

    for (final brightness in Brightness.values) {
      testWidgets(brightness.name, (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        configureDependencies(
          tokenStorage: FakeTokenStorage(),
          biometricAuthenticator: FakeBiometricAuthenticator(available: false),
          biometricStorage: FakeBiometricStorage(),
        );
        await tester.pumpWidget(const SaborPolitecnicoApp());
        await sl<SessionCubit>().restore();
        await tester.pumpAndSettle();

        final context = tester.element(find.text('¡Bienvenido de nuevo!'));
        expect(Theme.of(context).brightness, brightness);
        expect(
          context.colors,
          brightness == Brightness.dark ? AppPalette.dark : AppPalette.light,
        );
      });
    }
  });
}
