import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';
import 'package:sabor_politecnico/shared/widgets/password_requirements.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  home: Scaffold(body: child),
);

void main() {
  group('PasswordRequirements', () {
    late TextEditingController password;
    late TextEditingController confirm;

    setUp(() {
      password = TextEditingController();
      confirm = TextEditingController();
    });

    tearDown(() {
      password.dispose();
      confirm.dispose();
    });

    int metIcons(WidgetTester tester) =>
        find.byIcon(Icons.check_circle).evaluate().length;

    testWidgets('marca cada requisito al escribir, sin "minúscula"', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(PasswordRequirements(password: password, confirmation: confirm)),
      );

      expect(find.text('Al menos 8 caracteres'), findsOneWidget);
      expect(find.text('Una letra mayúscula (A–Z)'), findsOneWidget);
      expect(find.text('Un número'), findsOneWidget);
      expect(find.textContaining('carácter especial'), findsOneWidget);
      expect(find.text('Las contraseñas coinciden'), findsOneWidget);
      expect(find.textContaining('minúscula'), findsNothing);
      expect(metIcons(tester), 0);
      expect(find.byIcon(Icons.circle_outlined), findsNWidgets(5));

      password.text = 'abc1';
      await tester.pump();
      expect(metIcons(tester), 1); // solo el número

      password.text = 'Segura#2026';
      await tester.pump();
      expect(metIcons(tester), 4);

      confirm.text = 'Segura#2026';
      await tester.pump();
      expect(metIcons(tester), 5);
    });

    testWidgets('la Ñ no cuenta como mayúscula (igual que el backend)', (
      tester,
    ) async {
      password.text = 'ñandú#123';
      await tester.pumpWidget(_app(PasswordRequirements(password: password)));
      // 8+, número y especial; falta la mayúscula A–Z. Sin confirmación no
      // aparece "coinciden".
      expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
      expect(find.text('Las contraseñas coinciden'), findsNothing);
    });

    testWidgets('el lector dice "cumplido" o "pendiente"', (tester) async {
      final handle = tester.ensureSemantics();
      password.text = 'abcdefgh';
      await tester.pumpWidget(_app(PasswordRequirements(password: password)));

      expect(
        find.bySemanticsLabel('Al menos 8 caracteres: cumplido'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Un número: pendiente'), findsOneWidget);
      handle.dispose();
    });

    test('el error del campo remite a la lista en vez de repetirla', () {
      expect(newPasswordError(''), MessageCode.enterPassword);
      expect(newPasswordError('corta'), MessageCode.passwordRequirementsUnmet);
      expect(newPasswordError('Segura#2026'), isNull);
    });
  });

  group('campos obligatorios', () {
    testWidgets('muestra " *" y el lector dice "obligatorio"', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Column(
            children: [
              RequiredFieldsLegend(),
              TextField(
                decoration: InputDecoration(
                  label: FieldLabel('Nombres', isRequired: true),
                ),
              ),
              TextField(
                decoration: InputDecoration(
                  label: FieldLabel('Teléfono (opcional)'),
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.text('* Campo obligatorio'), findsOneWidget);
      expect(find.text('Nombres *', findRichText: true), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Nombres, obligatorio')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp(r'\*')), findsNothing);
      expect(find.text('Teléfono (opcional)'), findsOneWidget);
      handle.dispose();
    });
  });
}
