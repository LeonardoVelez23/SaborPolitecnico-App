import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';

/// Etiqueta de un campo de formulario. Si es obligatorio muestra " *" y el
/// lector de pantalla dice "obligatorio" en palabras (no "asterisco").
/// Se usa en `InputDecoration(label: FieldLabel(...))`.
///
/// Los opcionales llevan "(opcional)" en su propio texto (p. ej. el
/// teléfono), no un asterisco.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {this.isRequired = false, super.key});

  final String text;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    if (!isRequired) return Text(text);
    return Semantics(
      label: context.l10n.fieldRequiredSemantics(text),
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            text: text,
            children: [
              TextSpan(
                text: ' *',
                style: TextStyle(color: context.colors.danger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Leyenda "* Campo obligatorio" arriba de un formulario. El lector de
/// pantalla no la lee: cada campo ya anuncia "obligatorio".
class RequiredFieldsLegend extends StatelessWidget {
  const RequiredFieldsLegend({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      context.l10n.requiredFieldsLegend,
      key: const Key('required_fields_legend'),
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: context.colors.textSecondary),
    ),
  );
}
