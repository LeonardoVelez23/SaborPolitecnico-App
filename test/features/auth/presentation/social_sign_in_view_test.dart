import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/social_auth_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/link_social_account_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/social_sign_in_section.dart';

import '../../../helpers/fake_session_controller.dart';
import '../../../helpers/fake_token_storage.dart';
import '../../../helpers/social_fakes.dart';
import '../../../helpers/social_setup.dart';

void main() {
  late FakeSocialSignIn provider;
  late SessionCubit session;

  setUp(() {
    provider = FakeSocialSignIn();
    session = createTestSessionCubit(FakeTokenStorage());
  });

  tearDown(() => session.close());

  Future<void> pumpSection(WidgetTester tester, RoutedAdapter adapter) async {
    final login = SocialLoginUseCase(socialRepository(provider, adapter));
    final router = GoRouter(
      initialLocation: AppRoutes.login,
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => Scaffold(
            body: BlocProvider(
              create: (_) => SocialLoginViewModel(login, session),
              child: const SocialSignInSection(),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.completeRegistration,
          builder: (_, state) =>
              Text('completar ${(state.extra! as SocialProfile).nombres}'),
        ),
        GoRoute(
          path: AppRoutes.linkAccount,
          builder: (_, state) => Text('vincular ${state.extra}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('botón "Continuar con Google" de 48 dp con el separador "o"', (
    tester,
  ) async {
    await pumpSection(tester, RoutedAdapter({}));

    expect(find.text('Continuar con Google'), findsOneWidget);
    expect(find.text('o'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('social_google'))).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('cerrar la ventana de Google no muestra error', (tester) async {
    provider.token = null;
    await pumpSection(tester, RoutedAdapter({}));

    await tester.tap(find.byKey(const Key('social_google')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('social_error')), findsNothing);
    expect(find.text('Continuar con Google'), findsOneWidget);
  });

  testWidgets('cuenta nueva abre "Completa tu registro" con los datos', (
    tester,
  ) async {
    await pumpSection(
      tester,
      RoutedAdapter({
        'POST auth/social': (
          409,
          conflictBody('completar_registro', {
            'nombres': 'Ana',
            'apellidos': 'Mera',
            'correo': 'ana@gmail.com',
          }),
        ),
      }),
    );

    await tester.tap(find.byKey(const Key('social_google')));
    await tester.pumpAndSettle();

    expect(find.text('completar Ana'), findsOneWidget);
  });

  testWidgets('correo con cuenta abre "Vincula tu cuenta"', (tester) async {
    await pumpSection(
      tester,
      RoutedAdapter({
        'POST auth/social': (
          409,
          conflictBody('vincular_cuenta', {'correo': 'ana@espam.edu.ec'}),
        ),
      }),
    );

    await tester.tap(find.byKey(const Key('social_google')));
    await tester.pumpAndSettle();

    expect(find.text('vincular ana@espam.edu.ec'), findsOneWidget);
  });

  testWidgets('el servidor sin Google (503) muestra su mensaje', (
    tester,
  ) async {
    await pumpSection(
      tester,
      RoutedAdapter({
        'POST auth/social': (
          503,
          {'success': false, 'message': 'Ingreso con Google no disponible'},
        ),
      }),
    );

    await tester.tap(find.byKey(const Key('social_google')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('social_error')), findsOneWidget);
    expect(find.text('Ingreso con Google no disponible'), findsOneWidget);
  });

  testWidgets('vincular: explica la cuenta, pide la contraseña y ofrece '
      '"¿Olvidaste tu contraseña?"', (tester) async {
    provider.current = 'token';
    final repository = socialRepository(
      provider,
      RoutedAdapter({
        'POST auth/social/vincular': (
          401,
          {'success': false, 'message': 'Contraseña incorrecta'},
        ),
      }),
    );
    final vm = LinkSocialAccountViewModel(
      LinkSocialAccountUseCase(repository),
      SocialLoginUseCase(repository),
      session,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appLocales,
        home: BlocProvider.value(
          value: vm,
          child: const LinkSocialAccountView(email: 'ana@espam.edu.ec'),
        ),
      ),
    );

    expect(find.textContaining('ana@espam.edu.ec'), findsOneWidget);
    expect(find.byKey(const Key('link_forgot')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('link_password')), 'mala');
    await tester.tap(find.byKey(const Key('link_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Contraseña incorrecta'), findsOneWidget);
    await vm.close();
  });
}
