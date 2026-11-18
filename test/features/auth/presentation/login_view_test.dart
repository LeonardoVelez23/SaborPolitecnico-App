import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';

import '../../../helpers/biometric_fakes.dart';
import '../../../helpers/fake_token_storage.dart';

class _MockLoginUseCase extends Mock implements LoginUseCase {}

class _MockRepository extends Mock implements AuthRepository {}

void main() {
  late _MockLoginUseCase login;

  setUp(() => login = _MockLoginUseCase());

  Future<void> pumpLogin(WidgetTester tester, {bool expired = false}) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: BlocProvider(
            create: (_) => loginViewModelWithoutBiometric(
              login,
              SessionCubit(FakeTokenStorage()),
              _MockRepository(),
            ),
            child: LoginView(sessionExpired: expired),
          ),
        ),
      );

  testWidgets('envía lo escrito y muestra el error del servidor', (
    tester,
  ) async {
    when(
      () => login(
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => const Failed<AuthSession>(
        UnauthorizedFailure('Credenciales inválidas'),
      ),
    );
    await pumpLogin(tester);

    await tester.enterText(
      find.byKey(const Key('login_identifier')),
      'ana@espam.edu.ec',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'mala');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    verify(
      () => login(identifier: 'ana@espam.edu.ec', password: 'mala'),
    ).called(1);
    expect(find.text('Credenciales inválidas'), findsOneWidget);
  });

  testWidgets('marca los campos vacíos y no envía nada', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.text('Ingresa tu correo o identificación.'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña.'), findsOneWidget);
    verifyNever(
      () => login(
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('al corregir lo escrito se quita el error', (tester) async {
    when(
      () => login(
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => const Failed<AuthSession>(
        UnauthorizedFailure('Credenciales inválidas'),
      ),
    );
    await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login_identifier')), 'ana');
    await tester.enterText(find.byKey(const Key('login_password')), 'mala');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login_password')), 'otra');
    await tester.pump();

    expect(find.byKey(const Key('login_error')), findsNothing);
  });

  testWidgets('el ojo muestra y oculta la contraseña', (tester) async {
    await pumpLogin(tester);
    TextField passwordField() => tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('login_password')),
        matching: find.byType(TextField),
      ),
    );

    expect(passwordField().obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(passwordField().obscureText, isFalse);
  });

  testWidgets('avisa si la sesión expiró', (tester) async {
    await pumpLogin(tester, expired: true);
    expect(find.byKey(const Key('login_session_expired')), findsOneWidget);
    expect(find.textContaining('Tu sesión expiró'), findsOneWidget);

    await pumpLogin(tester);
    expect(find.byKey(const Key('login_session_expired')), findsNothing);
  });
}
