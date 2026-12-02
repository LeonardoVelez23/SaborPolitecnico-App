import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/config/remote_settings.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/app_update/data/repositories/update_preferences_impl.dart';
import 'package:sabor_politecnico/features/app_update/presentation/viewmodels/update_notice_viewmodel.dart';
import 'package:sabor_politecnico/features/app_update/presentation/views/update_required_view.dart';

import '../../helpers/biometric_fakes.dart';
import '../../helpers/fake_token_storage.dart';

void main() {
  group('actualización obligatoria (CA-51)', () {
    tearDown(sl.reset);

    testWidgets('con versión menor que la mínima solo se ve actualizar', (
      tester,
    ) async {
      configureDependencies(
        tokenStorage: FakeTokenStorage(),
        biometricAuthenticator: FakeBiometricAuthenticator(available: false),
        biometricStorage: FakeBiometricStorage(),
        appConfig: StaticAppConfig(
          settings: const RemoteSettings(minimumBuild: 5),
          installedBuild: 3,
        ),
        keyValueStore: MemoryKeyValueStore(),
      );
      await tester.pumpWidget(const SaborPolitecnicoApp());
      await sl<SessionCubit>().restore();
      await tester.pumpAndSettle();

      expect(find.text('Actualiza SaborHub'), findsOneWidget);
      expect(find.byKey(const Key('update_open_store')), findsOneWidget);
      expect(find.text('¡Bienvenido de nuevo!'), findsNothing);

      // Atrás no la cierra.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Actualiza SaborHub'), findsOneWidget);
      await sl<SessionCubit>().close();
    });
  });

  group('UpdateRequiredView', () {
    Future<void> pump(
      WidgetTester tester,
      TargetPlatform platform,
      List<Uri> opened,
    ) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: UpdateRequiredView(
          platform: platform,
          open: (url) async {
            opened.add(url);
            return true;
          },
        ),
      ),
    );

    testWidgets('Actualizar abre la ficha de Google Play', (tester) async {
      final opened = <Uri>[];
      await pump(tester, TargetPlatform.android, opened);

      await tester.tap(find.byKey(const Key('update_open_store')));
      await tester.pump();

      expect(
        opened.single.toString(),
        'https://play.google.com/store/apps/details?id=app.saborhub.com',
      );
      final button = tester.getSize(find.byKey(const Key('update_open_store')));
      expect(button.height, greaterThanOrEqualTo(48));
    });

    testWidgets('sin ficha de la App Store no muestra el botón en iOS', (
      tester,
    ) async {
      await pump(tester, TargetPlatform.iOS, []);

      expect(find.text('Actualiza SaborHub'), findsOneWidget);
      expect(find.byKey(const Key('update_open_store')), findsNothing);
    });
  });

  group('UpdateNoticeViewModel', () {
    AppConfig recommended() => StaticAppConfig(
      settings: const RemoteSettings(recommendedBuild: 9),
      installedBuild: 8,
    );

    blocTest<UpdateNoticeViewModel, bool>(
      'avisa la versión recomendada y recuerda que se cerró',
      build: () => UpdateNoticeViewModel(
        recommended(),
        UpdatePreferencesImpl(MemoryKeyValueStore()),
      ),
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.dismiss();
      },
      expect: () => [true, false],
    );

    blocTest<UpdateNoticeViewModel, bool>(
      'no vuelve a avisar la misma versión',
      build: () => UpdateNoticeViewModel(
        recommended(),
        UpdatePreferencesImpl(
          MemoryKeyValueStore({'pref_dismissed_recommended_build': '9'}),
        ),
      ),
      act: (viewModel) => viewModel.load(),
      expect: () => [false],
    );

    blocTest<UpdateNoticeViewModel, bool>(
      'sin versión recomendada no avisa',
      build: () => UpdateNoticeViewModel(
        StaticAppConfig(),
        UpdatePreferencesImpl(MemoryKeyValueStore()),
      ),
      act: (viewModel) => viewModel.load(),
      expect: () => <bool>[],
    );
  });
}
