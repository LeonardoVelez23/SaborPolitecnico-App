import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

/// Indicador de carga centrado.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(semanticsLabel: context.l10n.loading),
  );
}

/// Pantalla vacía o de error con ícono, título, texto y una acción opcional.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required String this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
    super.key,
  }) : failure = null;

  /// Error "No se pudo cargar" con el detalle de [failure] y "Reintentar".
  const MessageView.error({
    required this.failure,
    required VoidCallback onRetry,
    super.key,
  }) : icon = Icons.cloud_off_outlined,
       title = null,
       message = null,
       actionLabel = null,
       onAction = onRetry,
       isError = true;

  final IconData icon;

  /// Null solo en [MessageView.error] (usa el título traducido).
  final String? title;
  final String? message;
  final Failure? failure;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final title = this.title ?? l10n.loadError;
    final message = failure != null ? l10n.failure(failure!) : this.message;
    final actionLabel = this.actionLabel ?? (isError ? l10n.retry : null);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 56,
              color: isError
                  ? context.colors.danger
                  : context.colors.accentLight,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (message case final text?) ...[
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
            if (actionLabel case final label? when onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Vacío dentro de un `RefreshIndicator`: se puede arrastrar para recargar y
/// [child] queda centrado en el alto disponible, también en horizontal o con
/// letra grande, sin un espacio fijo arriba (UX-27).
class RefreshableMessageView extends StatelessWidget {
  const RefreshableMessageView({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    ),
  );
}
