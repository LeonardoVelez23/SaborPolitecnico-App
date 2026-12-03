import 'package:equatable/equatable.dart';

/// Aviso de membresía para el administrador del restaurante.
enum MembershipNotice { none, expiring, expired }

/// Estado del restaurante del empleado (`GET /restaurantes/mio/estado`).
class RestaurantStatus extends Equatable {
  const RestaurantStatus({
    required this.id,
    required this.nombre,
    required this.suspendido,
    this.motivo,
    this.suspendidoEn,
    this.membershipNotice = MembershipNotice.none,
    this.membershipEndsOn,
  });

  final int id;
  final String nombre;
  final bool suspendido;

  /// Mensaje que dejó la plataforma al suspenderlo.
  final String? motivo;
  final DateTime? suspendidoEn;

  /// `por_vencer` (expiring) o `vencida` (expired); si no, ninguno.
  final MembershipNotice membershipNotice;

  /// Día de vencimiento de la membresía (`membresia_vence_en`).
  final DateTime? membershipEndsOn;

  @override
  List<Object?> get props => [
    id,
    nombre,
    suspendido,
    motivo,
    suspendidoEn,
    membershipNotice,
    membershipEndsOn,
  ];
}
