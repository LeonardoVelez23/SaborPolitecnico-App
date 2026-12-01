import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Estimación aproximada del tiempo de traslado sin usar APIs externas de rutas.
///
/// Calcula la distancia urbana aproximada como `distancia en línea recta × 1,3`
/// y aplica velocidades promedio urbanas:
/// - **A pie**: 5 km/h (solo se ofrece hasta 3 km en línea recta).
/// - **En auto**: 30 km/h en ciudad.
///
/// Son valores orientativos y no reflejan tráfico en tiempo real ni desvíos.
class TravelTimeEstimate extends Equatable {
  const TravelTimeEstimate({
    required this.drivingMinutes,
    this.walkingMinutes,
  });

  /// Minutos estimados a pie (`null` si la distancia en línea recta supera 3 km).
  final int? walkingMinutes;

  /// Minutos estimados en auto en ciudad (mínimo 1 minuto).
  final int drivingMinutes;

  @override
  List<Object?> get props => [walkingMinutes, drivingMinutes];
}

/// Factor aplicado a la distancia en línea recta para aproximar calles urbanas.
const double urbanRouteFactor = 1.3;

/// Velocidad promedio a pie en km/h.
const double walkingSpeedKmh = 5.0;

/// Velocidad promedio en auto en ciudad en km/h.
const double drivingSpeedKmh = 30.0;

/// Distancia máxima en línea recta (en metros) para mostrar tiempo a pie.
const double maxWalkingDistanceMeters = 3000.0;

/// Calcula el tiempo estimado aproximado a partir de [straightLineMeters].
///
/// No consulta servicios externos (OSRM/Google): es una estimación basada en
/// `straightLineMeters × 1,3` a 5 km/h a pie (≤ 3 km) y 30 km/h en auto.
TravelTimeEstimate estimateTravelTime(double straightLineMeters) {
  final clamped = straightLineMeters < 0 ? 0.0 : straightLineMeters;
  final routeMeters = clamped * urbanRouteFactor;

  final drivingMetersPerMinute = drivingSpeedKmh * 1000 / 60;
  final driving = math.max(1, (routeMeters / drivingMetersPerMinute).round());

  int? walking;
  if (clamped <= maxWalkingDistanceMeters) {
    final walkingMetersPerMinute = walkingSpeedKmh * 1000 / 60;
    walking = math.max(1, (routeMeters / walkingMetersPerMinute).round());
  }

  return TravelTimeEstimate(
    walkingMinutes: walking,
    drivingMinutes: driving,
  );
}
