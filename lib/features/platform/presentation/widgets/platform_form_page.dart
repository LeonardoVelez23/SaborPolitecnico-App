import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';
import 'package:sabor_politecnico/shared/widgets/field_label.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Estructura común de los formularios del superadmin: leyenda de
/// obligatorios, campos, error del servidor junto al botón, botón ocupado
/// mientras envía y confirmación al salir con cambios sin guardar.
class PlatformFormPage extends StatefulWidget {
  const PlatformFormPage({
    required this.title,
    required this.submitLabel,
    required this.changes,
    required this.isDirty,
    required this.busy,
    required this.saved,
    required this.onSubmit,
    required this.children,
    this.failure,
    super.key,
  });

  final String title;
  final String submitLabel;

  /// Avisa cuando cambia algún campo (para recalcular [isDirty]).
  final Listenable changes;
  final bool Function() isDirty;
  final bool busy;

  /// Ya se guardó: salir no pide confirmación.
  final bool saved;
  final Failure? failure;
  final VoidCallback onSubmit;
  final List<Widget> children;

  @override
  State<PlatformFormPage> createState() => _PlatformFormPageState();
}

class _PlatformFormPageState extends State<PlatformFormPage> {
  final _errorKey = GlobalKey();

  @override
  void didUpdateWidget(PlatformFormPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.failure != null && widget.failure != oldWidget.failure) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _errorKey.currentContext;
        if (target != null && target.mounted) {
          Scrollable.ensureVisible(
            target,
            duration: MediaQuery.disableAnimationsOf(target)
                ? Duration.zero
                : const Duration(milliseconds: 200),
          );
        }
      });
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.platformDiscardTitle),
          content: Text(l10n.platformDiscardMessage),
          actions: [
            TextButton(
              key: const Key('discard_keep'),
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.platformDiscardKeep),
            ),
            TextButton(
              key: const Key('discard_confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.platformDiscardConfirm),
            ),
          ],
        );
      },
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.changes,
    builder: (context, _) => PopScope(
      canPop: widget.saved || !widget.isDirty(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: ListView(
          padding: context.centered(const EdgeInsets.all(16)),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            const RequiredFieldsLegend(),
            const SizedBox(height: 16),
            for (final child in widget.children) ...[
              child,
              const SizedBox(height: 16),
            ],
            if (widget.failure case final failure?) ...[
              KeyedSubtree(
                key: _errorKey,
                child: ErrorBanner(message: context.l10n.failure(failure)),
              ),
              const SizedBox(height: 16),
            ],
            BusyButton(
              key: const Key('form_submit'),
              label: widget.submitLabel,
              busy: widget.busy,
              onPressed: widget.onSubmit,
            ),
          ],
        ),
      ),
    ),
  );
}
