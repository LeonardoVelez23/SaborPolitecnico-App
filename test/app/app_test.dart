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

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  testWidgets('con sesión abre el menú', (tester) async {
    await startApp(tester, token: 'jwt');

    expect(find.widgetWithText(AppBar, 'Menú'), findsOneWidget);
  });

  testWidgets('la barra inferior cambia de pestaña', (tester) async {
    await startApp(tester, token: 'jwt');

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Perfil'), findsOneWidget);
    expect(find.text('Términos y condiciones'), findsOneWidget);
  });

  testWidgets('desde el login se abre el registro', (tester) async {
    await startApp(tester);

    await tester.ensureVisible(find.byKey(const Key('login_register')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login_register')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Crear cuenta'), findsOneWidget);
  });

  testWidgets('cerrar sesión desde el perfil vuelve al login', (tester) async {
    await startApp(tester, token: 'jwt');
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_logout_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  testWidgets('cerrar sesión vuelve al login', (tester) async {
    await startApp(tester, token: 'jwt');

    await sl<SessionCubit>().end();
    await tester.pumpAndSettle();

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });
}
