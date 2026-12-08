import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';

/// «Nota: sin cebolla» con ícono; el lector de pantalla oye «Nota: …».
class NoteText extends StatelessWidget {
  const NoteText({required this.note, super.key});

  final String note;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.noteLabel(note);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.sticky_note_2_outlined,
            size: 16,
            color: context.colors.textSecondary,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.colors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
