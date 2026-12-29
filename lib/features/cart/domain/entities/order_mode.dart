/// Modalidad del pedido (RN-08, M14). [apiValue] es lo que espera el backend.
enum OrderMode {
  /// Pedido desde la app para retirar en el restaurante.
  enLinea('en línea'),

  /// Para consumir en el restaurante.
  presencial('presencial'),

  /// Entrega a domicilio por repartidor del restaurante.
  domicilio('domicilio');

  const OrderMode(this.apiValue);

  final String apiValue;
}
