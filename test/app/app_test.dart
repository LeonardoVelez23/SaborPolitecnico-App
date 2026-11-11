import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

import '../helpers/fake_token_storage.dart';

void main() {
  tearDown(sl.reset);

  Future<void> startApp(WidgetTester tester, {String? token}) async {
    configureDependencies(tokenStorage: FakeTokenStorage(token));
    await tester.pumpWidget(const SaborPolitecnicoApp());
    await sl<SessionCubit>().restore();
    await tester.pumpAndSettle();
  }

  testWidgets('sin sesión abre el login', (tester) async {
    await startApp(tester);

    expect(find.widgetWithText(AppBar, 'Iniciar sesión'), findsOneWidget);
  });

  testWidgets('con sesión abre el menú', (tester) async {
    await startApp(tester, token: 'jwt');

    expect(find.widgetWithText(AppBar, 'Menú'), findsOneWidget);
  });

  testWidgets('cerrar sesión vuelve al login', (tester) async {
    await startApp(tester, token: 'jwt');

    await sl<SessionCubit>().end();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Iniciar sesión'), findsOneWidget);
  });
}
