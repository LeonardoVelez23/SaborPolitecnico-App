import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/get_legal_version_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/register_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/register_view.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';

import '../../../helpers/fake_session_controller.dart';
import '../../../helpers/fake_token_storage.dart';

class _MockRegister extends Mock implements RegisterUseCase {}

class _MockLegalVersion extends Mock implements GetLegalVersionUseCase {}

class _MockLogin extends Mock implements LoginUseCase {}

void main() {
  late _MockLegalVersion legalVersion;
  late SessionCubit session;
  late RegisterViewModel viewModel;
  late Completer<Result<String>> legal;

  setUp(() {
    legalVersion = _MockLegalVersion();
    when(() => legalVersion()).thenAnswer((_) => legal.future);
    session = createTestSessionCubit(FakeTokenStorage());
    viewModel = RegisterViewModel(
      _MockRegister(),
      legalVersion,
      _MockLogin(),
      session,
    );
  });

  tearDown(() async {
    await viewModel.close();
    await session.close();
  });

  Future<void> pump(WidgetTester tester) async {
    // Alto suficiente para que el formulario entero esté construido.
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Se crea dentro de la prueba para que complete en su reloj simulado.
    legal = Completer();
    unawaited(viewModel.loadLegalVersion());
    await tester.pumpWidget(
      BlocProvider.value(
        value: viewModel,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: const RegisterView(),
        ),
      ),
    );
  }

  BusyButton submit(WidgetTester tester) =>
      tester.widget<BusyButton>(find.byKey(const Key('register_submit')));

  String? hint(WidgetTester tester) => tester
      .widgetList<Text>(find.byKey(const Key('register_submit_hint')))
      .firstOrNull
      ?.data;

  testWidgets('explica por qué "Crear cuenta" está inactivo (UX-12)', (
    tester,
  ) async {
    await pump(tester);

    // Mientras cargan los términos.
    expect(submit(tester).onPressed, isNull);
    expect(
      find.text('Cargando términos y condiciones…'),
      findsAtLeastNWidgets(1),
    );
    expect(hint(tester), 'Cargando términos y condiciones…');

    // Cargados pero sin aceptar.
    legal.complete(const Success('2026-11-24'));
    await tester.pump();
    expect(submit(tester).onPressed, isNull);
    expect(
      hint(tester),
      'Acepta los términos y la política de datos para crear tu cuenta.',
    );

    // Aceptados: el botón se activa y la ayuda desaparece.
    await tester.tap(find.byKey(const Key('register_accept')));
    await tester.pump();
    expect(submit(tester).onPressed, isNotNull);
    expect(find.byKey(const Key('register_submit_hint')), findsNothing);
  });
}
