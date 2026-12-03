import 'package:equatable/equatable.dart';

/// Estado de la membresía de un restaurante (`membresia_estado`).
enum MembershipStatus {
  sinFecha,
  alDia,
  porVencer,
  vencida;

  static MembershipStatus fromApi(Object? value) => switch (value) {
    'al_dia' => alDia,
    'por_vencer' => porVencer,
    'vencida' => vencida,
    _ => sinFecha,
  };
}

/// Restaurante de la plataforma visto por el superadmin (`GET /restaurantes`).
class Restaurant extends Equatable {
  const Restaurant({
    required this.id,
    required this.nombre,
    required this.suspendido,
    required this.membership,
    this.motivo,
    this.suspendidoEn,
    this.venceEn,
    this.diasRestantes,
    this.sucursalesTotal = 0,
    this.ruc,
    this.telefono,
    this.correo,
  });

  final int id;
  final String nombre;
  final bool suspendido;

  /// Por qué se suspendió.
  final String? motivo;
  final DateTime? suspendidoEn;

  final MembershipStatus membership;

  /// Día de vencimiento (solo fecha); `null` si no tiene.
  final DateTime? venceEn;

  /// Negativo si ya venció; `null` sin fecha.
  final int? diasRestantes;
  final int sucursalesTotal;
  final String? ruc;
  final String? telefono;
  final String? correo;

  @override
  List<Object?> get props => [
    id,
    nombre,
    suspendido,
    motivo,
    suspendidoEn,
    membership,
    venceEn,
    diasRestantes,
    sucursalesTotal,
    ruc,
    telefono,
    correo,
  ];
}

/// Sucursal de un restaurante (`GET /sucursales/gestion`).
class PlatformBranch extends Equatable {
  const PlatformBranch({
    required this.id,
    required this.restauranteId,
    required this.nombre,
    required this.direccion,
    required this.activa,
  });

  final int id;
  final int restauranteId;
  final String nombre;
  final String direccion;
  final bool activa;

  @override
  List<Object?> get props => [id, restauranteId, nombre, direccion, activa];
}
