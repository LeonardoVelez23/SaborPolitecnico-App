import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';

/// Dirección de entrega guardada por el cliente (M14, fase 1).
/// Entidad compartida en `core/domain` para que `addresses` y `cart` no se
/// importen entre sí.
class DeliveryAddress extends Equatable {
  const DeliveryAddress({
    required this.id,
    required this.alias,
    required this.calle,
    required this.latitud,
    required this.longitud,
    this.referencia,
  });

  final int id;
  final String alias;
  final String calle;
  final String? referencia;
  final double latitud;
  final double longitud;

  /// Coordenadas del punto de entrega.
  GeoPoint get location => GeoPoint(latitud, longitud);

  @override
  List<Object?> get props => [id, alias, calle, referencia, latitud, longitud];
}
