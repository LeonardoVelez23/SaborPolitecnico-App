import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/validators.dart';

/// Lista en vivo de los requisitos de la contraseña (RNF-05), debajo del
/// campo donde se crea una. Usa [Validators.passwordChecks], la misma regla
/// que valida el formulario y que aplica el backend, así nunca divergen.
///
/// Cada ítem cambia de ícono (no solo de color) y el lector de pantalla
/// dice "cumplido" o "pendiente". No se anuncia en cada tecla: solo una vez
/// cuando la contraseña cumple todo.
class PasswordRequirements extends StatefulWidget {
  const PasswordRequirements({
    required this.password,
    this.confirmation,
    super.key,
  });

  final TextEditingController password;

  /// Si hay campo de confirmación, se agrega "Las contraseñas coinciden".
  final TextEditingController? confirmation;

  @override
  State<PasswordRequirements> createState() => _PasswordRequirementsState();
}

class _PasswordRequirementsState extends State<PasswordRequirements> {
  bool _wasAllMet = false;

  Listenable get _listenable =>
      Listenable.merge([widget.password, ?widget.confirmation]);

  @override
  void initState() {
    super.initState();
    _wasAllMet = _allMet;
    _listenable.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(PasswordRequirements oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.password != widget.password ||
        oldWidget.confirmation != widget.confirmation) {
      Listenable.merge([
        oldWidget.password,
        ?oldWidget.confirmation,
      ]).removeListener(_onChanged);
      _listenable.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    _listenable.removeListener(_onChanged);
    super.dispose();
  }

  bool get _matches {
    final confirmation = widget.confirmation;
    return confirmation != null &&
        widget.password.text.isNotEmpty &&
        widget.password.text == confirmation.text;
  }

  bool get _allMet =>
      Validators.passwordChecks(widget.password.text).allMet &&
      (widget.confirmation == null || _matches);

  void _onChanged() {
    final allMet = _allMet;
    if (allMet && !_wasAllMet && mounted) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          context.l10n.passwordReqAllMet,
          Directionality.of(context),
        ),
      );
    }
    _wasAllMet = allMet;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final checks = Validators.passwordChecks(widget.password.text);
    return Column(
      key: const Key('password_requirements'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.passwordRequirementsTitle,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: 4),
        _RequirementItem(label: l10n.passwordReqLength, met: checks.minLength),
        _RequirementItem(
          label: l10n.passwordReqUppercase,
          met: checks.uppercase,
        ),
        _RequirementItem(label: l10n.passwordReqNumber, met: checks.number),
        _RequirementItem(label: l10n.passwordReqSpecial, met: checks.special),
        if (widget.confirmation != null)
          _RequirementItem(label: l10n.passwordReqMatch, met: _matches),
      ],
    );
  }
}

class _RequirementItem extends StatelessWidget {
  const _RequirementItem({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = met ? colors.success : colors.textSecondary;
    return Semantics(
      label: met
          ? context.l10n.passwordReqMet(label)
          : context.l10n.passwordReqPending(label),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                met ? Icons.check_circle : Icons.circle_outlined,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: met ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error del campo de una contraseña nueva cuando la lista ya muestra los
/// requisitos: no repite la política entera, remite a la lista.
MessageCode? newPasswordError(String? value) {
  final code = Validators.password(value);
  return code == MessageCode.passwordPolicy
      ? MessageCode.passwordRequirementsUnmet
      : code;
}
