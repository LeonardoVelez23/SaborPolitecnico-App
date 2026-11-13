/// Tipo de cliente (RF-01). [label] es también el valor que espera la API.
enum TipoCliente {
  estudiante('Estudiante'),
  docente('Docente'),
  administrativo('Personal Administrativo'),
  externo('Persona externa');

  const TipoCliente(this.label);

  final String label;

  /// Desde el valor de la API (`'Estudiante'`, ...).
  static TipoCliente? tryParse(Object? value) =>
      values.where((t) => t.label == value).firstOrNull;
}
