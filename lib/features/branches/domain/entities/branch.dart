import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_delivery.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_schedule.dart';

/// Sucursal de un restaurante que el cliente puede elegir (DERCAS 12, RF-37).
class Branch extends Equatable {
  const Branch({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.restauranteId,
    required this.restauranteNombre,
    required this.abierta,
    this.telefono,
    this.latitud,
    this.longitud,
    this.horario,
    this.googlePlaceId,
    this.cuisineTags = const [],
    this.ratingAverage,
    this.ratingCount = 0,
    this.estimatedMinutes,
    this.pausadaHasta,
    this.motivoPausa,
    this.envio,
  });

  final int id;
  final String nombre;
  final String direccion;
  final int restauranteId;
  final String restauranteNombre;

  /// Atiende ahora según su horario (lo calcula el servidor).
  final bool abierta;
  final String? telefono;

  /// Coordenadas del local (opcionales: el administrador puede no tenerlas).
  final double? latitud;
  final double? longitud;

  /// Horario semanal del local (`null` = sin restricción de horario).
  final BranchSchedule? horario;

  /// Identificador del local en Google Maps (RF-88); `null` si no lo tiene.
  final String? googlePlaceId;

  /// Claves del catálogo de cocinas (`etiquetas_cocina`), p. ej. `mariscos`.
  final List<String> cuisineTags;

  /// Nota promedio de los clientes (1 decimal); `null` si nadie calificó.
  final double? ratingAverage;

  /// Cantidad de calificaciones recibidas.
  final int ratingCount;

  /// Minutos aproximados de preparación (`tiempo_estimado_min`); `null` si el
  /// local no lo informa.
  final int? estimatedMinutes;

  /// Hasta cuándo el local no recibe pedidos en línea (RF-100); `null` si no
  /// está en pausa.
  final DateTime? pausadaHasta;

  /// Motivo que dejó el personal al pausar; `null` si no dio uno.
  final String? motivoPausa;

  /// Datos de envío a domicilio (`envio`); `null` si el local no ofrece envíos.
  final BranchDelivery? envio;

  /// Ofrece envío a domicilio.
  bool get hasDelivery => envio != null;

  /// En pausa en el instante [now]: una pausa que ya pasó no cuenta.
  bool isPausedAt(DateTime now) =>
      pausadaHasta != null && now.isBefore(pausadaHasta!);

  /// Hay nota que mostrar.
  bool get hasRating => ratingCount > 0 && ratingAverage != null;

  /// Ubicación del local, si se conocen ambas coordenadas.
  GeoPoint? get location => switch ((latitud, longitud)) {
    (final double lat, final double lng) => GeoPoint(lat, lng),
    _ => null,
  };

  @override
  List<Object?> get props => [
    id,
    nombre,
    direccion,
    restauranteId,
    restauranteNombre,
    abierta,
    telefono,
    latitud,
    longitud,
    horario,
    googlePlaceId,
    cuisineTags,
    ratingAverage,
    ratingCount,
    estimatedMinutes,
    pausadaHasta,
    motivoPausa,
    envio,
  ];
}
