import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/splash/splash_view.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/shared/widgets/entrance.dart';
import 'package:sabor_politecnico/shared/widgets/saborhub_logo.dart';

Widget _app(Widget home, {bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: home,
);

double _opacityOf(WidgetTester tester, Finder finder) => tester
    .widget<FadeTransition>(
      find.ancestor(of: finder, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

void main() {
  testWidgets('el splash muestra el símbolo en el centro, con su Hero', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const SplashView()));

    final symbol = find.descendant(
      of: find.byType(Hero),
      matching: find.byType(CustomPaint),
    );
    expect(find.byType(Hero), findsOneWidget);
    expect(
      tester.getCenter(find.byType(Hero)),
      tester.getCenter(find.byType(Scaffold)),
    );
    expect(tester.getSize(symbol), const Size.square(SplashView.symbolSize));
  });

  testWidgets('el nombre aparece con un fundido', (tester) async {
    await tester.pumpWidget(_app(const SplashView()));
    final name = find.byType(SaborHubName);

    expect(_opacityOf(tester, name), 0);
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, name), 1);
  });

  testWidgets('con "reducir movimiento" el nombre ya está visible', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const SplashView(), reduceMotion: true));

    expect(_opacityOf(tester, find.byType(SaborHubName)), 1);
  });

  testWidgets('con "reducir movimiento" el símbolo no vuela (A11Y-06)', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const SplashView(), reduceMotion: true));

    expect(find.byType(Hero), findsNothing);
    expect(find.byType(SaborHubLogo), findsOneWidget);
  });

  testWidgets(
    'Entrance anima y, sin movimiento, muestra el contenido tal cual',
    (tester) async {
      await tester.pumpWidget(_app(const Entrance(child: Text('hola'))));
      expect(find.byType(Opacity), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);

      await tester.pumpWidget(
        _app(const Entrance(child: Text('hola')), reduceMotion: true),
      );
      expect(find.byType(Opacity), findsNothing);
      expect(find.text('hola'), findsOneWidget);
    },
  );
}
