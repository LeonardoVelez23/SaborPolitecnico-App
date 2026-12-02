import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';

/// Aceptación de los términos y la política de datos (LOPDP), en el
/// registro con contraseña (RF-01) y al completar el registro con Google
/// (RF-50).
class LegalConsent extends StatelessWidget {
  const LegalConsent({
    required this.legalStatus,
    required this.accepted,
    required this.enabled,
    required this.onChanged,
    required this.onRetry,
    super.key,
  });

  final LegalVersionStatus legalStatus;
  final bool accepted;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (legalStatus == LegalVersionStatus.failure) {
      return Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: context.colors.warning),
          const SizedBox(width: 8),
          Expanded(child: Text(context.l10n.registerTermsLoadError)),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      );
    }

    final ready = legalStatus == LegalVersionStatus.ready;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (legalStatus == LegalVersionStatus.loading)
          Semantics(
            container: true,
            liveRegion: true,
            child: Row(
              children: [
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(context.l10n.registerTermsLoading)),
              ],
            ),
          ),
        CheckboxListTile(
          key: const Key('register_accept'),
          value: accepted,
          onChanged: enabled && ready ? (v) => onChanged(v ?? false) : null,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.registerAccept, style: textTheme.bodyMedium),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () =>
                  context.push(AppRoutes.legalDocument('terminos')),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: Text(context.l10n.registerViewTerms),
            ),
            TextButton.icon(
              onPressed: () =>
                  context.push(AppRoutes.legalDocument('privacidad')),
              icon: const Icon(Icons.privacy_tip_outlined, size: 18),
              label: Text(context.l10n.registerViewPrivacy),
            ),
          ],
        ),
      ],
    );
  }
}
