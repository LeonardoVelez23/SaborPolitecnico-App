/// Aviso con sonido y vibración de pedidos nuevos para el personal (RF-101).
/// Las vistas y los ViewModels dependen de esta interfaz, nunca del plugin
/// de notificaciones.
abstract interface class NewOrderAlert {
  /// Pide el permiso de notificaciones del sistema si aún no se pidió.
  Future<void> ensurePermission();

  /// Avisa que llegaron [count] pedidos nuevos.
  Future<void> notify(int count);
}

/// Sin aviso (tests y plataformas sin notificaciones locales).
class NoopNewOrderAlert implements NewOrderAlert {
  const NoopNewOrderAlert();

  @override
  Future<void> ensurePermission() async {}

  @override
  Future<void> notify(int count) async {}
}
