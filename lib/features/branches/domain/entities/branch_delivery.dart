import 'package:equatable/equatable.dart';

/// Configuración de envío a domicilio de una sucursal (M14, fase 1).
/// `null` en [Branch.envio] significa que el local no ofrece entregas.
class BranchDelivery extends Equatable {
  const BranchDelivery({
    required this.radioKm,
    required this.costo,
    required this.minimo,
    required this.minutosExtra,
  });

  final double radioKm;
  final double costo;
  final double minimo;
  final int minutosExtra;

  @override
  List<Object?> get props => [radioKm, costo, minimo, minutosExtra];
}
