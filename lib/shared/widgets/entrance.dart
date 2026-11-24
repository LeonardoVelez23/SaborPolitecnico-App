import 'package:flutter/widgets.dart';

/// Entrada suave de un bloque al abrir la pantalla: aparece con un fundido y
/// sube [offset] dp. [delay] es la fracción de [duration] que espera antes de
/// empezar (para escalonar bloques). Con "reducir movimiento" no se anima.
class Entrance extends StatelessWidget {
  const Entrance({
    required this.child,
    this.delay = 0,
    this.duration = const Duration(milliseconds: 520),
    this.offset = 16,
    super.key,
  }) : assert(delay >= 0 && delay < 1);

  final Widget child;
  final double delay;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Interval(delay, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, offset * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
