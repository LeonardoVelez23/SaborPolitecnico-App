import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/recover_password_view.dart';

class _MockRequest extends Mock implements RequestPasswordResetUseCase {}

class _MockReset extends Mock implements ResetPasswordUseCase {}

void main() {
  late _MockRequest request;
  late RecoverPasswordViewModel viewModel;

  setUp(() {
    request = _MockRequest();
    when(() => request(any())).thenAnswer((_) async => const Success(null));
    viewModel = RecoverPasswordViewModel(request, _MockReset());
  });

  tearDown(() => viewModel.close());

  Future<void> toCodeStep(WidgetTester tester) async {
    // Pantalla de teléfono alta: con la lista de requisitos de la
    // contraseña, "Reenviar" queda más abajo.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider.value(
        value: viewModel,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: const RecoverPasswordView(),
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('recover_email')),
      'ana@espam.edu.ec',
    );
    await tester.tap(find.byKey(const Key('recover_send')));
    await tester.pump();
  }

  TextButton resend(WidgetTester tester) =>
      tester.widget<TextButton>(find.byKey(const Key('recover_resend')));

  testWidgets('el código acepta solo dígitos (UX-14)', (tester) async {
    await toCodeStep(tester);

    await tester.enterText(find.byKey(const Key('recover_otp')), '12a-3 45');

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('recover_otp')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, '12345');
    expect(field.keyboardType, TextInputType.number);
    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('Reenviar espera 60 s con cuenta regresiva (UX-14)', (
    tester,
  ) async {
    await toCodeStep(tester);

    expect(resend(tester).onPressed, isNull);
    expect(find.text('Reenviar código en 60 s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Reenviar código en 59 s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 59));
    expect(find.text('Reenviar código'), findsOneWidget);
    expect(resend(tester).onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('recover_resend')));
    await tester.pump();
    verify(() => request('ana@espam.edu.ec')).called(2);
    expect(resend(tester).onPressed, isNull);
    await tester.pump(const Duration(seconds: 61));
  });
}
