import 'package:flutter/material.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';

/// Campo de texto de los formularios del superadmin: etiqueta con " *" si es
/// obligatorio y el error de validación (o del servidor) bajo el campo.
class PlatformTextField extends StatelessWidget {
  const PlatformTextField({
    required this.controller,
    required this.label,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.helperText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final bool isRequired;
  final bool enabled;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    autofillHints: autofillHints,
    textCapitalization: textCapitalization,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    decoration: InputDecoration(
      label: FieldLabel(label, isRequired: isRequired),
      helperText: helperText,
      helperMaxLines: 3,
      errorText: errorText,
      errorMaxLines: 3,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
    ),
  );
}
