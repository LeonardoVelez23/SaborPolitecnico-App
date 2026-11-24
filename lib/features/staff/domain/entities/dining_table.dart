import 'package:equatable/equatable.dart';

/// Mesa de la sucursal (`GET /mesas`, RN-39).
class DiningTable extends Equatable {
  const DiningTable({
    required this.id,
    required this.nombre,
    required this.ocupada,
    required this.pedidosAbiertos,
    required this.totalPendiente,
  });

  final int id;
  final String nombre;

  /// Tiene pedidos abiertos: sin entregar, o entregados sin pago aprobado.
  final bool ocupada;
  final int pedidosAbiertos;
  final double totalPendiente;

  @override
  List<Object?> get props => [
    id,
    nombre,
    ocupada,
    pedidosAbiertos,
    totalPendiente,
  ];
}
