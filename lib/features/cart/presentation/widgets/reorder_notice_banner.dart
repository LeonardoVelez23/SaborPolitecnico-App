import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/reorder.dart';

/// Resumen de «Pedir de nuevo»: cuántos productos se agregaron y cuáles no
/// están, cambiaron de precio o bajaron de cantidad.
class ReorderNoticeBanner extends StatelessWidget {
  const ReorderNoticeBanner({
    required this.notice,
    required this.onDismiss,
    super.key,
  });

  final ReorderNotice notice;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = [
      l10n.reorderAdded(notice.added),
      if (notice.unavailable.isNotEmpty)
        l10n.reorderUnavailable(notice.unavailable.join(', ')),
      if (notice.priceChanged.isNotEmpty)
        l10n.reorderPriceChanged(notice.priceChanged.join(', ')),
      if (notice.adjusted.isNotEmpty)
        l10n.reorderAdjusted(notice.adjusted.join(', ')),
    ];
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('cart_reorder_notice'),
        padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
        decoration: BoxDecoration(
          color: context.colors.infoMuted,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Icon(Icons.replay, color: context.colors.info),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, line) in lines.indexed)
                      Text(
                        line,
                        style: i == 0
                            ? textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: context.colors.textPrimary,
                              )
                            : textTheme.bodyMedium?.copyWith(
                                color: context.colors.textPrimary,
                              ),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              key: const Key('cart_reorder_notice_close'),
              tooltip: l10n.reorderDismiss,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
