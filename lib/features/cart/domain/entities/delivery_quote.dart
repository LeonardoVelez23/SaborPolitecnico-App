import 'package:equatable/equatable.dart';

/// Motivo por el que `POST /entregas/cotizar` indica que el envío no está
/// disponible (`codigo` del contrato 3.4).
enum DeliveryUnavailableReason {
  envioNoDisponible('envio_no_disponible'),
  fueraDeCobertura('fuera_de_cobertura'),
  minimoNoAlcanzado('minimo_no_alcanzado'),
  unknown('');

  const DeliveryUnavailableReason(this.apiValue);

  final String apiValue;

  static DeliveryUnavailableReason? tryParse(Object? value) {
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty) return null;
    return values.where((r) => r.apiValue == value).firstOrNull ?? unknown;
  }
}

/// Resultado de `POST /entregas/cotizar` para una combinación de sucursal,
/// dirección y subtotal.
class DeliveryQuote extends Equatable {
  const DeliveryQuote({
    required this.disponible,
    required this.costoEnvio,
    required this.minimo,
    required this.minutosExtra,
    required this.sucursalId,
    required this.direccionId,
    required this.subtotal,
    this.motivo,
    this.distanciaKm,
  });

  final bool disponible;
  final DeliveryUnavailableReason? motivo;
  final double? distanciaKm;
  final double costoEnvio;
  final double minimo;
  final int minutosExtra;

  /// Parámetros con los que se pidió esta cotización (para descartar
  /// cotizaciones desactualizadas).
  final int sucursalId;
  final int direccionId;
  final double subtotal;

  /// Total redondeado a centavos (subtotal + costo de envío).
  double get total => ((subtotal + costoEnvio) * 100).round() / 100;

  /// Cuánto falta para alcanzar el mínimo de pedido (0 si ya se cumple).
  double get missingForMinimum {
    final diff = minimo - subtotal;
    if (diff <= 0) return 0;
    return (diff * 100).round() / 100;
  }

  /// Verifica si esta cotización corresponde exactamente al carrito y
  /// dirección actuales.
  bool matches({
    required int sucursalId,
    required int direccionId,
    required double subtotal,
  }) =>
      this.sucursalId == sucursalId &&
      this.direccionId == direccionId &&
      (this.subtotal - subtotal).abs() < 0.005;

  @override
  List<Object?> get props => [
    disponible,
    motivo,
    distanciaKm,
    costoEnvio,
    minimo,
    minutosExtra,
    sucursalId,
    direccionId,
    subtotal,
  ];
}
