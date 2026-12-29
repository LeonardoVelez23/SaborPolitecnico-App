import 'package:equatable/equatable.dart';

/// Datos que envía el cliente para crear o editar una dirección de entrega.
class AddressInput extends Equatable {
  const AddressInput({
    required this.alias,
    required this.calle,
    required this.latitud,
    required this.longitud,
    this.referencia,
  });

  final String alias;
  final String calle;
  final String? referencia;
  final double latitud;
  final double longitud;

  @override
  List<Object?> get props => [alias, calle, referencia, latitud, longitud];
}
