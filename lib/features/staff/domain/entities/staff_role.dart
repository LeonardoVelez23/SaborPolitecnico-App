/// Pantallas del personal en la app (RF-54). El router las une con sus rutas.
enum StaffTab { pedidos, cocina, listos, mesas, perfil }

/// Rol del personal (DERCAS 2.2). Decide qué pestañas ve y qué puede hacer.
enum StaffRole {
  admin,
  cajero,
  empleado,
  cocinero,
  mesero;

  /// `null` para `cliente`; un cargo desconocido es `empleado`, como en el
  /// backend.
  static StaffRole? fromApi(String? value) {
    final rol = value?.trim().toLowerCase();
    if (rol == null || rol.isEmpty || rol == 'cliente') return null;
    return values.where((r) => r.name == rol).firstOrNull ?? empleado;
  }

  /// Caja: cobra, cancela y avanza cualquier estado (admin, cajero, empleado).
  bool get isCashier => this == admin || this == cajero || this == empleado;

  /// Toma pedidos de mesa (RF-56).
  bool get canTakeOrders => isCashier || this == mesero;

  /// Barra inferior del rol: la primera pestaña es su inicio.
  List<StaffTab> get tabs => switch (this) {
    mesero => const [StaffTab.mesas, StaffTab.listos, StaffTab.perfil],
    cocinero => const [StaffTab.cocina, StaffTab.perfil],
    _ => const [StaffTab.pedidos, StaffTab.mesas, StaffTab.perfil],
  };

  StaffTab get home => tabs.first;
}

/// Quién hace los cambios: el empleado de la sesión.
class StaffActor {
  const StaffActor({required this.id, required this.role, this.sucursalId});

  final int id;
  final StaffRole role;

  /// `null` si el empleado no tiene sucursal (admin de restaurante).
  final int? sucursalId;
}
