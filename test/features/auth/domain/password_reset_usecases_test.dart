import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/repositories/auth_repository.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/reset_password_usecase.dart';

class _MockRepository extends Mock implements AuthRepository {}

void main() {
  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.requestPasswordReset(any()),
    ).thenAnswer((_) async => const Success(null));
    when(
      () => repository.resetPassword(
        email: any(named: 'email'),
        otp: any(named: 'otp'),
        newPassword: any(named: 'newPassword'),
      ),
    ).thenAnswer((_) async => const Success(null));
  });

  group('RequestPasswordResetUseCase', () {
    test('normaliza el correo', () async {
      await RequestPasswordResetUseCase(repository)(' Ana@Espam.edu.ec ');
      verify(() => repository.requestPasswordReset('ana@espam.edu.ec'));
    });

    test('rechaza un correo inválido sin llamar a la API', () async {
      final result = await RequestPasswordResetUseCase(repository)('ana');
      expect((result as Failed).failure, isA<ValidationFailure>());
      verifyNever(() => repository.requestPasswordReset(any()));
    });
  });

  group('ResetPasswordUseCase', () {
    final reset = ResetPasswordUseCase(_MockRepository());

    test('envía correo, código y contraseña', () async {
      final result = await ResetPasswordUseCase(repository)(
        email: 'ana@espam.edu.ec',
        otp: ' 123456 ',
        newPassword: 'Nueva#2026',
        confirmPassword: 'Nueva#2026',
      );

      expect(result, isA<Success<void>>());
      verify(
        () => repository.resetPassword(
          email: 'ana@espam.edu.ec',
          otp: '123456',
          newPassword: 'Nueva#2026',
        ),
      );
    });

    for (final (caso, otp, pass, confirm) in [
      ('código corto', '123', 'Nueva#2026', 'Nueva#2026'),
      ('contraseña débil', '123456', 'nueva', 'nueva'),
      ('no coinciden', '123456', 'Nueva#2026', 'Nueva#2027'),
    ]) {
      test('rechaza: $caso', () async {
        final result = await reset(
          email: 'ana@espam.edu.ec',
          otp: otp,
          newPassword: pass,
          confirmPassword: confirm,
        );
        expect((result as Failed).failure, isA<ValidationFailure>());
      });
    }
  });
}
