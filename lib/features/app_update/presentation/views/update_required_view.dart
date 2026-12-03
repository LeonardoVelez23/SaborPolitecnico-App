import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/app_update/presentation/widgets/open_store.dart';
import 'package:sabor_politecnico/shared/widgets/saborhub_logo.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Actualización obligatoria (RF-52, CA-51): no se puede cerrar ni volver
/// atrás; solo abrir la tienda.
class UpdateRequiredView extends StatelessWidget {
  const UpdateRequiredView({this.open = openStore, this.platform, super.key});

  final OpenStore open;

  /// Plataforma para elegir la tienda (en los tests se fija).
  final TargetPlatform? platform;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final url = storeUrlFor(platform ?? defaultTargetPlatform);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: context.colors.bgPrimary,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ExcludeSemantics(
                      child: Center(child: SaborHubLogo(showName: false)),
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.updateRequiredTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.updateRequiredMessage,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                    if (url != null) ...[
                      const SizedBox(height: 32),
                      FilledButton.icon(
                        key: const Key('update_open_store'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.system_update),
                        label: Text(l10n.updateAction),
                        onPressed: () => unawaited(_open(context, url)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, Uri url) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = context.l10n.updateOpenError;
    if (!await open(url)) {
      messenger.showAppSnackBar(content: Text(error));
    }
  }
}
