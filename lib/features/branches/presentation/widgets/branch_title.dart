import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

/// Título de la barra del menú: sucursal y restaurante elegidos. Al tocarlo
/// se cambia de sucursal.
class BranchTitle extends StatelessWidget {
  const BranchTitle({required this.branch, required this.onTap, super.key});

  final Branch branch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      hint: context.l10n.branchChange,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        // Al menos 48 dp de alto para el dedo (UX-16).
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      branch.restauranteNombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      branch.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.expand_more),
            ],
          ),
        ),
      ),
    );
  }
}
