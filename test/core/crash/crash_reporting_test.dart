import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/crash/crash_preferences.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/crash_reports_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/widgets/crash_reports_switch.dart';

class _RecordingReporter extends NoopCrashReporter {
  final List<bool> collection = [];

  @override
  Future<void> setCollectionEnabled({required bool enabled}) async =>
      collection.add(enabled);
}

void main() {
  late CrashPreferences preferences;
  late _RecordingReporter reporter;
  late CrashReportingSettings settings;

  setUp(() {
    preferences = StoreCrashPreferences(MemoryKeyValueStore());
    reporter = _RecordingReporter();
    settings = CrashReportingSettings(reporter, preferences);
  });

  test('en depuración nunca se activa la recolección (RN-37)', () async {
    await settings.apply();
    await settings.setEnabled(enabled: true);

    expect(reporter.collection, [false, false]);
  });

  blocTest<CrashReportsViewModel, bool?>(
    'lee la preferencia (activada por defecto) y la cambia',
    build: () => CrashReportsViewModel(settings),
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.setEnabled(enabled: false);
    },
    expect: () => [true, false],
    verify: (_) async =>
        expect(await preferences.readCrashReportsEnabled(), isFalse),
  );

  testWidgets('el interruptor de Privacidad apaga los reportes', (
    tester,
  ) async {
    final viewModel = CrashReportsViewModel(settings);
    addTearDown(viewModel.close);
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: Scaffold(
          body: BlocProvider.value(
            value: viewModel,
            child: const CrashReportsSwitch(),
          ),
        ),
      ),
    );

    expect(find.text('Enviar reportes de fallos'), findsOneWidget);
    final toggle = find.byKey(const Key('crash_reports_switch'));
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(await preferences.readCrashReportsEnabled(), isFalse);
  });
}
