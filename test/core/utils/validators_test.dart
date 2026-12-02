import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';

void main() {
  group('password (misma política que el backend)', () {
    test('acepta una contraseña que cumple todo', () {
      expect(Validators.password('Segura#2026'), isNull);
      expect(Validators.password('Ñandú_123A'), isNull);
    });

    test('rechaza las que no cumplen', () {
      expect(Validators.password(''), MessageCode.enterPassword);
      for (final p in ['Ab#1', 'sinmayus#1', 'SinNumero#', 'SinEspecial1']) {
        expect(Validators.password(p), MessageCode.passwordPolicy, reason: p);
      }
    });

    test('igual que el backend: la Ñ no es mayúscula y la ñ es especial', () {
      // /[A-Z]/ y /[^A-Za-z0-9]/ de backend/src/utils/password.js.
      expect(Validators.password('Ñandú_123'), MessageCode.passwordPolicy);
      expect(Validators.password('Contraseña1'), isNull);
    });

    test('passwordChecks marca cada requisito por separado', () {
      final checks = Validators.passwordChecks('abc1');
      expect(checks.minLength, isFalse);
      expect(checks.uppercase, isFalse);
      expect(checks.number, isTrue);
      expect(checks.special, isFalse);
      expect(checks.allMet, isFalse);
      expect(Validators.passwordChecks('Segura#2026').allMet, isTrue);
    });
  });

  test('email', () {
    expect(Validators.email('ana@espam.edu.ec'), isNull);
    expect(Validators.email(' ana@espam.edu.ec '), isNull);
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('ana@espam'), isNotNull);
    expect(Validators.email('ana espam@x.ec'), isNotNull);
  });

  test('teléfono es opcional', () {
    expect(Validators.optionalPhone(null), isNull);
    expect(Validators.optionalPhone(''), isNull);
    expect(Validators.optionalPhone('098 765-4321'), isNull);
    expect(Validators.optionalPhone('+593987654321'), isNull);
    expect(Validators.optionalPhone('12ab'), isNotNull);
  });

  test('otp de 6 dígitos', () {
    expect(Validators.otp('123456'), isNull);
    expect(Validators.otp('12345'), isNotNull);
    expect(Validators.otp('12345a'), isNotNull);
  });

  test('confirmar contraseña', () {
    expect(Validators.confirmPassword('Abc#1234', 'Abc#1234'), isNull);
    expect(Validators.confirmPassword('Abc#1235', 'Abc#1234'), isNotNull);
  });
}
