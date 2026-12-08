import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';

/// Pide la nota de un producto (hasta [Cart.maxNota] caracteres). Devuelve el
/// texto, `''` si se quitó o `null` si se cerró sin cambios.
Future<String?> showNoteSheet(BuildContext context, {String? initial}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NoteSheet(initial: initial),
    );

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({this.initial});

  final String? initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.cartNoteTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('cart_note_field'),
            controller: _controller,
            autofocus: true,
            maxLength: Cart.maxNota,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(hintText: l10n.cartNoteHint),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.initial != null)
                TextButton(
                  key: const Key('cart_note_remove'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => Navigator.of(context).pop(''),
                  child: Text(l10n.cartNoteRemove),
                ),
              FilledButton(
                key: const Key('cart_note_save'),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: _save,
                child: Text(l10n.cartNoteSave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
