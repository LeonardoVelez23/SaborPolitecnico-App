import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_state.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';

/// Términos y condiciones o política de datos, servidos por el backend.
class LegalView extends StatelessWidget {
  const LegalView({super.key});

  static String titleFor(BuildContext context, LegalDocumentType type) =>
      switch (type) {
        LegalDocumentType.terminos => context.l10n.legalTerms,
        LegalDocumentType.privacidad => context.l10n.legalPrivacyShort,
      };

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<LegalViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(titleFor(context, viewModel.type))),
      body: BlocBuilder<LegalViewModel, LegalState>(
        builder: (context, state) => switch (state.status) {
          LegalStatus.loading => const LoadingView(),
          LegalStatus.failure => MessageView.error(
            failure: state.error,
            onRetry: viewModel.load,
          ),
          LegalStatus.ready => _Document(document: state.document!),
        },
      ),
    );
  }
}

class _Document extends StatelessWidget {
  const _Document({required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SelectionArea(
      child: ListView(
        padding: context.centered(const EdgeInsets.fromLTRB(20, 20, 20, 40)),
        children: [
          Text(
            document.titulo,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.colors.accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.legalVersion(document.version),
            style: textTheme.bodySmall?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          // Los textos legales los envía el backend solo en español.
          if (context.l10n.legalSpanishOnly case final note
              when note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              note,
              style: textTheme.bodySmall?.copyWith(
                color: context.colors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          for (final section in document.secciones) ...[
            const SizedBox(height: 24),
            Text(
              section.titulo,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            for (final parrafo in section.parrafos) ...[
              const SizedBox(height: 8),
              Text(
                parrafo,
                style: textTheme.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
