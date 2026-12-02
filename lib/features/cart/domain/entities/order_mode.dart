/// Modalidad del pedido (RN-08). [apiValue] es lo que espera el backend.
enum OrderMode {
  /// Pedido desde la app para retirar en el restaurante.
  enLinea('en línea'),

  /// Para consumir en el restaurante.
  presencial('presencial');

  const OrderMode(this.apiValue);

  final String apiValue;
}
