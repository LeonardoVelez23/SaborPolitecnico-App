import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/features/app_update/presentation/viewmodels/update_notice_viewmodel.dart';
import 'package:sabor_politecnico/features/app_update/presentation/widgets/open_store.dart';
import 'package:sabor_politecnico/shared/widgets/info_banner.dart';

/// Avisos remotos sobre el menú (RF-52, RF-53): la actualización
/// recomendada (se puede cerrar) y el aviso general de Remote Config.
class RemoteNotices extends StatelessWidget {
  const RemoteNotices({this.notice, this.open = openStore, super.key});

  /// Aviso general (`aviso_texto` con `aviso_activo`).
  final String? notice;

  final OpenStore open;

  @override
  Widget build(BuildContext context) {
    final showUpdate = context.watch<UpdateNoticeViewModel>().state;
    final url = storeUrlFor(defaultTargetPlatform);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showUpdate) _UpdateBanner(url: url, open: open),
        if (showUpdate && notice != null) const SizedBox(height: 8),
        if (notice case final text?)
          InfoBanner(key: const Key('remote_notice'), message: text),
      ],
    );
  }
}

class _UpdateBanner extends StatelessWidget {
  const _UpdateBanner({required this.url, required this.open});

  final Uri? url;
  final OpenStore open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<UpdateNoticeViewModel>();
    return Semantics(
      container: true,
      key: const Key('update_recommended'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 4),
        decoration: BoxDecoration(
          color: context.colors.infoMuted,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.system_update, color: context.colors.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.updateRecommendedMessage,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  key: const Key('update_recommended_dismiss'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => unawaited(viewModel.dismiss()),
                  child: Text(l10n.updateLater),
                ),
                if (url case final store?)
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => unawaited(open(store)),
                    child: Text(l10n.updateAction),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
