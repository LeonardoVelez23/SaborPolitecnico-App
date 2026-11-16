import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';

import '../helpers/biometric_fakes.dart';
import '../helpers/fake_token_storage.dart';
import '../helpers/menu_fixtures.dart';

class _MockGetMenu extends Mock implements GetMenuUseCase {}

/// Como [testWidgets], pero al final cierra la sesión para cancelar sus
/// temporizadores de vencimiento e inactividad.
void appTest(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      await body(tester);
      await sl<SessionCubit>().close();
    });

void main() {
  tearDown(sl.reset);

  Future<void> startApp(WidgetTester tester, {String? token}) async {
    configureDependencies(
      tokenStorage: FakeTokenStorage(token),
      biometricAuthenticator: FakeBiometricAuthenticator(available: false),
      biometricStorage: FakeBiometricStorage(),
    );
    await tester.pumpWidget(const SaborPolitecnicoApp());
    await sl<SessionCubit>().restore();
    await tester.pumpAndSettle();
  }

  appTest('sin sesión abre el login', (tester) async {
    await startApp(tester);

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  appTest('con sesión abre el menú', (tester) async {
    await startApp(tester, token: 'jwt');

    expect(find.widgetWithText(AppBar, 'Menú'), findsOneWidget);
  });

  appTest('la barra inferior cambia de pestaña', (tester) async {
    await startApp(tester, token: 'jwt');

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Perfil'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Términos y condiciones'), 200);
    expect(find.text('Términos y condiciones'), findsOneWidget);
  });

  appTest('desde el login se abre el registro', (tester) async {
    await startApp(tester);

    await tester.ensureVisible(find.byKey(const Key('login_register')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login_register')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Crear cuenta'), findsOneWidget);
  });

  appTest('cerrar sesión desde el perfil vuelve al login', (tester) async {
    await startApp(tester, token: 'jwt');
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('profile_logout')),
      200,
    );
    // Que quede por encima de la barra inferior.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_logout_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  appTest('cerrar sesión vuelve al login', (tester) async {
    await startApp(tester, token: 'jwt');

    await sl<SessionCubit>().end();
    await tester.pumpAndSettle();

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  appTest('agregar desde el menú suma en el carrito', (tester) async {
    configureDependencies(
      tokenStorage: FakeTokenStorage('jwt'),
      biometricAuthenticator: FakeBiometricAuthenticator(available: false),
      biometricStorage: FakeBiometricStorage(),
    );
    final getMenu = _MockGetMenu();
    when(getMenu.call).thenAnswer(
      (_) async => Success(
        Menu(
          categories: const [almuerzos],
          products: [product(id: 7, nombre: 'Seco de pollo')],
        ),
      ),
    );
    sl
      ..unregister<GetMenuUseCase>()
      ..registerSingleton<GetMenuUseCase>(getMenu);
    await tester.pumpWidget(const SaborPolitecnicoApp());
    await sl<SessionCubit>().restore();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_to_cart_7')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cart_badge')), findsWidgets);
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.text('Carrito'));
    await tester.pumpAndSettle();
    expect(find.text('Seco de pollo'), findsOneWidget);
    expect(find.byKey(const Key('cart_place_order')), findsOneWidget);
  });
}
