import 'package:equatable/equatable.dart';

/// Pedido recién creado: número y total calculado por el servidor.
class PlacedOrder extends Equatable {
  const PlacedOrder({required this.id, required this.total});

  final int id;
  final double total;

  @override
  List<Object?> get props => [id, total];
}
