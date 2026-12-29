/// Pantallas del personal en la app (RF-54). El router las une con sus rutas.
/// El orden define las ramas del shell: agregar nuevas pestañas siempre al final.
enum StaffTab {
  pedidos,
  cocina,
  listos,
  mesas,
  perfil,

  /// Solo el superadmin: restaurantes y membresías de la plataforma.
  restaurantes,

  /// Productos y pausa de pedidos (cocinero, cajero y admin de sucursal).
  productos,

  /// Solo el repartidor: entregas a domicilio de su sucursal (M14).
  entregas,
}

/// Hasta dónde llega el cargo (RN-21).
enum StaffScope { platform, restaurant, branch }

/// Rol del personal (DERCAS 2.2). Decide qué pestañas ve y qué puede hacer.
enum StaffRole {
  /// Cargo `superadmin`: la dueña de la plataforma.
  superadmin,

  /// Cargo `admin_restaurante`: todas las sucursales de su restaurante.
  adminRestaurante,

  /// Cargo `admin`: una sucursal.
  admin,
  cajero,
  empleado,
  cocinero,
  mesero,

  /// Cargo `repartidor`: entregas a domicilio de su sucursal (M14).
  repartidor;

  /// `null` para `cliente`; un cargo desconocido es `empleado`, como en el
  /// backend.
  static StaffRole? fromApi(String? value) {
    final rol = value?.trim().toLowerCase();
    if (rol == null || rol.isEmpty || rol == 'cliente') return null;
    return switch (rol) {
      'admin' => admin,
      'cajero' => cajero,
      'cocinero' => cocinero,
      'mesero' => mesero,
      'repartidor' => repartidor,
      _ => empleado,
    };
  }

  /// Rol de la sesión: el `cargo` distingue al superadmin, al admin de
  /// restaurante y al repartidor.
  static StaffRole? of(String? rol, {String? cargo}) {
    final base = fromApi(rol);
    if (base == null) return null;
    return switch (cargo?.trim().toLowerCase()) {
      'superadmin' => superadmin,
      'admin_restaurante' => adminRestaurante,
      'repartidor' => repartidor,
      _ => base,
    };
  }

  /// Caja: cobra, cancela y avanza cualquier estado (admin, cajero, empleado).
  bool get isCashier =>
      this == admin ||
      this == adminRestaurante ||
      this == cajero ||
      this == empleado;

  /// Administra un restaurante o una sucursal: ve el aviso de membresía y
  /// puede cancelar un pedido `en camino`.
  bool get isRestaurantAdmin => this == admin || this == adminRestaurante;

  /// Trabaja con `GET /pedidos` del local (ni superadmin ni repartidor).
  bool get usesOrders => this != superadmin && this != repartidor;

  /// Su gestión completa está en el panel web.
  bool get managesFromWeb => this == superadmin || this == adminRestaurante;

  StaffScope get scope => switch (this) {
    superadmin => StaffScope.platform,
    adminRestaurante => StaffScope.restaurant,
    _ => StaffScope.branch,
  };

  /// Marca productos como agotados y pausa los pedidos de su sucursal
  /// (RF-99, RF-100): cocinero, cajero, empleado (caja) y admin de sucursal;
  /// el mesero y el repartidor no.
  bool get canManageAvailability =>
      this == admin || this == cajero || this == cocinero || this == empleado;

  /// Oye el aviso de pedidos nuevos (RF-101): cocina y caja.
  bool get hearsNewOrders => canManageAvailability;

  /// Recibe el aviso de pedidos demorados sin confirmar (RF-102): admin de
  /// sucursal, cajero y empleado (caja). Además necesita sucursal, lo que
  /// decide quien lo usa; ni cocina, ni mesero, ni repartidor, ni el alcance
  /// de restaurante o plataforma.
  bool get receivesDelayAlerts =>
      this == admin || this == cajero || this == empleado;

  /// Entrega un pedido sin su código de retiro cuando se agotaron los
  /// intentos: solo el admin de sucursal.
  bool get canDeliverWithoutCode => this == admin;

  /// Toma pedidos de mesa (RF-56).
  bool get canTakeOrders => isCashier || this == mesero;

  /// Barra inferior del rol: la primera pestaña es su inicio.
  List<StaffTab> get tabs => switch (this) {
    superadmin => const [StaffTab.restaurantes, StaffTab.perfil],
    mesero => const [StaffTab.mesas, StaffTab.listos, StaffTab.perfil],
    cocinero => const [StaffTab.cocina, StaffTab.productos, StaffTab.perfil],
    repartidor => const [StaffTab.entregas, StaffTab.perfil],
    admin || cajero || empleado => const [
      StaffTab.pedidos,
      StaffTab.mesas,
      StaffTab.productos,
      StaffTab.perfil,
    ],
    adminRestaurante => const [
      StaffTab.pedidos,
      StaffTab.mesas,
      StaffTab.perfil,
    ],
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
