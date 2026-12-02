import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';

/// `sucursal: {id, nombre, restaurante: {id, nombre}}` de Mis pedidos y Mis
/// pagos. Sin él (respuesta antigua o incompleta) devuelve `null`.
abstract final class OrderPlaceModel {
  static OrderPlace? fromJson(Object? json) {
    if (json case {
      'nombre': final String sucursal,
      'restaurante': {'nombre': final String restaurante},
    }) {
      return OrderPlace(restaurante: restaurante, sucursal: sucursal);
    }
    return null;
  }
}
