import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/star_rating_input.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/shared/widgets/busy_button.dart';
import 'package:sabor_politecnico/shared/widgets/error_banner.dart';

/// Calificación del pedido: «¿Cómo estuvo tu pedido?» con 5 estrellas si
/// está entregado y sin calificar; si ya tiene, «Calificaste con N estrellas».
/// Sin [createViewModel] solo se muestra la calificación existente.
class OrderRatingCard extends StatelessWidget {
  const OrderRatingCard({
    required this.order,
    required this.createViewModel,
    required this.onRated,
    super.key,
  });

  final Order order;

  /// Crea el viewmodel del pedido; `null` si la pantalla no ofrece calificar.
  final OrderRatingViewModel Function(int orderId)? createViewModel;

  /// Se llamó tras guardar la calificación (recarga Mis pedidos).
  final VoidCallback onRated;

  @override
  Widget build(BuildContext context) {
    final factory = createViewModel;
    if (order.canRate && factory != null) {
      return BlocProvider(
        key: ValueKey('rating_${order.id}'),
        create: (_) => factory(order.id),
        child: _RatingForm(onRated: onRated),
      );
    }
    final stars = order.calificacion;
    if (stars == null) return const SizedBox.shrink();
    return _RatingShell(child: _RatedText(stars: stars));
  }
}

class _RatingShell extends StatelessWidget {
  const _RatingShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    key: const Key('order_rating_card'),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class _RatedText extends StatelessWidget {
  const _RatedText({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.star, color: context.colors.highlightText),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          context.l10n.orderRated(stars),
          key: const Key('order_rated_text'),
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class _RatingForm extends StatelessWidget {
  const _RatingForm({required this.onRated});

  final VoidCallback onRated;

  Future<void> _submit(BuildContext context) async {
    final viewModel = context.read<OrderRatingViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final thanks = context.l10n.orderRateThanks;
    if (!await viewModel.submit()) return;
    onRated();
    messenger
      ..hideCurrentSnackBar()
      ..showAppSnackBar(content: Text(thanks));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<OrderRatingViewModel, OrderRatingState>(
      builder: (context, state) {
        final viewModel = context.read<OrderRatingViewModel>();
        if (state.rated case final stars?) {
          return _RatingShell(child: _RatedText(stars: stars));
        }
        return _RatingShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.orderRateTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              StarRatingInput(
                value: state.selected,
                enabled: !state.submitting,
                onChanged: viewModel.select,
              ),
              if (state.error case final failure?) ...[
                const SizedBox(height: 8),
                ErrorBanner(message: l10n.failure(failure)),
              ],
              const SizedBox(height: 12),
              BusyButton(
                key: const Key('order_rate_submit'),
                label: l10n.orderRateSubmit,
                busy: state.submitting,
                onPressed: state.canSubmit
                    ? () => unawaited(_submit(context))
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
