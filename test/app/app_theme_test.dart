import 'dart:math' as math;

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

  group('contraste mínimo de la paleta (docs/design/paleta.md)', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
    }

    for (final (name, p) in [
      ('claro', AppPalette.light),
      ('oscuro', AppPalette.dark),
    ]) {
      test(name, () {
        // Texto normal: 4,5:1.
        for (final (fg, bg) in [
          (p.textPrimary, p.bgPrimary),
          (p.textSecondary, p.bgPrimary),
          (p.textMuted, p.bgPrimary),
          (p.accent, p.bgPrimary),
          (p.accent, p.bgSecondary),
          (p.onAccent, p.accent),
          (p.highlightText, p.bgPrimary),
          (p.highlightText, p.bgSecondary),
          (p.danger, p.bgSecondary),
          // Texto sobre rellenos (revisión UX 24-11-2026).
          (p.onHighlight, p.highlight),
          (p.onDanger, p.danger),
          // Chips de estado: texto sobre su *Muted, encima de cada fondo.
          for (final bg in [p.bgPrimary, p.bgSecondary]) ...[
            (p.success, Color.alphaBlend(p.successMuted, bg)),
            (p.warning, Color.alphaBlend(p.warningMuted, bg)),
            (p.info, Color.alphaBlend(p.infoMuted, bg)),
            (p.danger, Color.alphaBlend(p.dangerMuted, bg)),
          ],
        ]) {
          expect(contrast(fg, bg), greaterThanOrEqualTo(4.5));
        }
        // Elementos de interfaz e insignias: 3:1.
        expect(contrast(p.highlight, p.bgPrimary), greaterThanOrEqualTo(3));
        // Contorno de los campos sobre los tres fondos (WCAG 1.4.11).
        for (final bg in [p.bgPrimary, p.bgSecondary, p.bgTertiary]) {
          expect(contrast(p.borderStrong, bg), greaterThanOrEqualTo(3));
        }
      });
    }
  });

  test('el contador del carrito usa el acento tomate', () {
    expect(
      AppTheme.light.badgeTheme.backgroundColor,
      AppPalette.light.highlight,
    );
    expect(AppTheme.dark.badgeTheme.backgroundColor, AppPalette.dark.highlight);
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
