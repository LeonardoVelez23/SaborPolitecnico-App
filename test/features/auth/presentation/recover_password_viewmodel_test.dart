import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';

class _MockRequest extends Mock implements RequestPasswordResetUseCase {}

class _MockReset extends Mock implements ResetPasswordUseCase {}

void main() {
  late _MockRequest request;
  late _MockReset reset;

  setUp(() {
    request = _MockRequest();
    reset = _MockReset();
  });

  void stubReset(Result<void> result) => when(
    () => reset(
      email: any(named: 'email'),
      otp: any(named: 'otp'),
      newPassword: any(named: 'newPassword'),
      confirmPassword: any(named: 'confirmPassword'),
    ),
  ).thenAnswer((_) async => result);

  const codeStep = RecoverPasswordState(
    step: RecoverStep.code,
    email: 'ana@espam.edu.ec',
    infoMessage: RecoverPasswordViewModel.codeSentMessage,
  );

  blocTest<RecoverPasswordViewModel, RecoverPasswordState>(
    'pedir el código pasa al paso de código',
    setUp: () =>
        when(() => request(any())).thenAnswer((_) async => const Success(null)),
    build: () => RecoverPasswordViewModel(request, reset),
    act: (vm) => vm.requestCode(' Ana@espam.edu.ec'),
    expect: () => [const RecoverPasswordState(isLoading: true), codeStep],
  );

  blocTest<RecoverPasswordViewModel, RecoverPasswordState>(
    'un código incorrecto muestra el error y sigue en el paso',
    setUp: () => stubReset(
      const Failed(ServerFailure('El código OTP es incorrecto o ha expirado.')),
    ),
    build: () => RecoverPasswordViewModel(request, reset),
    seed: () => codeStep,
    act: (vm) => vm.resetPassword(
      otp: '000000',
      newPassword: 'Nueva#2026',
      confirmPassword: 'Nueva#2026',
    ),
    expect: () => [
      const RecoverPasswordState(
        step: RecoverStep.code,
        email: 'ana@espam.edu.ec',
        isLoading: true,
      ),
      const RecoverPasswordState(
        step: RecoverStep.code,
        email: 'ana@espam.edu.ec',
        errorMessage: 'El código OTP es incorrecto o ha expirado.',
      ),
    ],
  );

  blocTest<RecoverPasswordViewModel, RecoverPasswordState>(
    'con el código correcto termina',
    setUp: () => stubReset(const Success(null)),
    build: () => RecoverPasswordViewModel(request, reset),
    seed: () => codeStep,
    act: (vm) => vm.resetPassword(
      otp: '123456',
      newPassword: 'Nueva#2026',
      confirmPassword: 'Nueva#2026',
    ),
    verify: (vm) {
      expect(vm.state.step, RecoverStep.done);
      verify(
        () => reset(
          email: 'ana@espam.edu.ec',
          otp: '123456',
          newPassword: 'Nueva#2026',
          confirmPassword: 'Nueva#2026',
        ),
      );
    },
  );

  blocTest<RecoverPasswordViewModel, RecoverPasswordState>(
    'cambiar correo vuelve al inicio',
    build: () => RecoverPasswordViewModel(request, reset),
    seed: () => codeStep,
    act: (vm) => vm.changeEmail(),
    expect: () => [const RecoverPasswordState()],
  );
}
