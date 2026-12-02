import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Página que entra y sale con un fundido (arranque y login). Con "reducir
/// movimiento" cambia sin animación.
CustomTransitionPage<void> fadeTransitionPage(
  GoRouterState state,
  Widget child,
) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 450),
  reverseTransitionDuration: const Duration(milliseconds: 250),
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      MediaQuery.disableAnimationsOf(context)
      ? child
      : FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        ),
);

/// Vista genérica para rutas o parámetros inválidos.
class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) =>
      MessageView(icon: Icons.help_outline, title: context.l10n.pageNotFound);
}
