/// Rol que asigna `logrod_backend` al iniciar sesión (RF-03).
enum UserRole {
  cliente,
  admin,
  cajero,
  cocinero,
  mesero,
  empleado,
  repartidor;

  /// Convierte el valor `rol` del backend. Un valor desconocido se trata
  /// como `empleado`, igual que hace el backend con cargos no reconocidos.
  static UserRole fromApi(String? value) => UserRole.values.firstWhere(
    (role) => role.name == value?.trim().toLowerCase(),
    orElse: () => UserRole.empleado,
  );
}
