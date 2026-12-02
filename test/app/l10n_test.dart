import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/l10n/app_localizations_en.dart';
import 'package:sabor_politecnico/l10n/app_localizations_es.dart';

import '../helpers/biometric_fakes.dart';
import '../helpers/fake_token_storage.dart';

void main() {
  test('español e inglés tienen las mismas claves', () {
    Set<String> keys(String file) =>
        (jsonDecode(File('lib/l10n/$file').readAsStringSync()) as Map).keys
            .cast<String>()
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('app_en.arb'), keys('app_es.arb'));
  });

  test('cada MessageCode tiene texto en los dos idiomas', () {
    for (final l10n in [AppLocalizationsEs(), AppLocalizationsEn()]) {
      for (final code in MessageCode.values) {
        expect(l10n.message(code), isNotEmpty, reason: code.name);
      }
    }
  });

  test(
    'un error del backend se muestra tal cual; uno de la app, traducido',
    () {
      final en = AppLocalizationsEn();
      expect(
        en.failure(const ServerFailure('Stock insuficiente')),
        'Stock insuficiente',
      );
      expect(
        en.failure(const NetworkFailure('', code: MessageCode.network)),
        en.msgNetwork,
      );
    },
  );

  group('idioma del dispositivo', () {
    tearDown(sl.reset);

    Future<void> pumpApp(WidgetTester tester, Locale locale) async {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(
        () => tester.platformDispatcher.localesTestValue = const [
          Locale('es', 'EC'),
        ],
      );
      configureDependencies(
        tokenStorage: FakeTokenStorage(),
        biometricAuthenticator: FakeBiometricAuthenticator(available: false),
        biometricStorage: FakeBiometricStorage(),
      );
      await tester.pumpWidget(const SaborPolitecnicoApp());
      await sl<SessionCubit>().restore();
      await tester.pumpAndSettle();
    }

    testWidgets('en inglés', (tester) async {
      await pumpApp(tester, const Locale('en', 'US'));
      expect(find.text('Welcome back!'), findsOneWidget);
    });

    testWidgets('un idioma no soportado usa español', (tester) async {
      await pumpApp(tester, const Locale('fr', 'FR'));
      expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
    });
  });
}
