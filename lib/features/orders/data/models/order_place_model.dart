import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

/// `sucursal: {id, nombre, restaurante: {id, nombre}}` de Mis pedidos y Mis
/// pagos. Sin él (respuesta antigua o incompleta) devuelve `null`.
abstract final class OrderPlaceModel {
  static OrderPlace? fromJson(Object? json) {
    if (json case {
      'nombre': final String sucursal,
      'restaurante': {'nombre': final String restaurante},
    }) {
      final id = json['id'];
      return OrderPlace(
        restaurante: restaurante,
        sucursal: sucursal,
        sucursalId: id is int ? id : null,
      );
    }
    return null;
  }
}
