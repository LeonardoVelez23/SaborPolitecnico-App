import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';

/// Logo vectorial de SaborHub: el símbolo (campana de servir con una red de
/// tres puntos, la plataforma que une restaurantes) y el nombre.
///
/// Se dibuja con la paleta del tema, así sirve en claro y en oscuro sin
/// fondo blanco. La versión SVG para otros usos está en
/// `assets/logo/saborhub_logo.svg`.
class SaborHubLogo extends StatelessWidget {
  const SaborHubLogo({
    this.symbolSize = 88,
    this.showName = true,
    this.heroTag,
    super.key,
  });

  /// Etiqueta del `Hero` del símbolo: une el splash con el login.
  static const String symbolHeroTag = 'saborhub_symbol';

  /// Lado del símbolo, en dp.
  final double symbolSize;

  /// Muestra "SaborHub" debajo del símbolo.
  final bool showName;

  /// Si no es null, el símbolo vuela entre pantallas con este `Hero`.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final painted = CustomPaint(
      size: Size.square(symbolSize),
      painter: SaborHubSymbolPainter(
        dome: colors.accent,
        network: colors.onAccent,
        knob: colors.highlight,
      ),
    );
    // Con "reducir movimiento" el símbolo no vuela entre pantallas (A11Y-06).
    final tag = MediaQuery.disableAnimationsOf(context) ? null : heroTag;
    final symbol = tag == null ? painted : Hero(tag: tag, child: painted);
    if (!showName) return symbol;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [symbol, const SizedBox(height: 8), const SaborHubName()],
    );
  }
}

/// "SaborHub": "Sabor" en el color de marca y "Hub" en naranja brasa.
class SaborHubName extends StatelessWidget {
  const SaborHubName({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Sabor',
            style: TextStyle(color: colors.accent),
          ),
          TextSpan(
            text: 'Hub',
            style: TextStyle(color: colors.highlightText),
          ),
        ],
      ),
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Símbolo en una caja de 100 × 100, escalado al tamaño pedido.
class SaborHubSymbolPainter extends CustomPainter {
  const SaborHubSymbolPainter({
    required this.dome,
    required this.network,
    required this.knob,
  });

  final Color dome;
  final Color network;
  final Color knob;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 100;
    canvas
      ..save()
      ..translate(
        (size.width - 100 * scale) / 2,
        (size.height - 100 * scale) / 2,
      )
      ..scale(scale);

    final domePaint = Paint()..color = dome;
    // Campana: media circunferencia sobre la bandeja.
    canvas
      ..drawPath(
        Path()
          ..moveTo(18, 64)
          ..arcTo(
            Rect.fromCircle(center: const Offset(50, 64), radius: 32),
            math.pi,
            math.pi,
            false,
          )
          ..close(),
        domePaint,
      )
      // Bandeja.
      ..drawRRect(
        RRect.fromLTRBR(10, 68, 90, 76, const Radius.circular(4)),
        domePaint,
      )
      // Asa de la campana (el acento naranja brasa).
      ..drawCircle(const Offset(50, 28), 6, Paint()..color = knob);

    // Red de tres puntos: los restaurantes unidos por la plataforma.
    const points = [Offset(36, 56), Offset(50, 44), Offset(64, 56)];
    final line = Paint()
      ..color = network
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(points[0].dx, points[0].dy)
        ..lineTo(points[1].dx, points[1].dy)
        ..lineTo(points[2].dx, points[2].dy)
        ..close(),
      line,
    );
    final dot = Paint()..color = network;
    for (final point in points) {
      canvas.drawCircle(point, 4.5, dot);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SaborHubSymbolPainter old) =>
      old.dome != dome || old.network != network || old.knob != knob;
}
