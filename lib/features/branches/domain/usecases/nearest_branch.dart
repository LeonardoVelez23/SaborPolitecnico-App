import 'dart:math' as math;

import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

/// Radio medio de la Tierra, en metros.
const double _earthRadius = 6371000;

/// Distancia en línea recta entre [a] y [b], en metros (fórmula de
/// haversine). Basta para comparar sucursales de una ciudad.
double distanceInMeters(GeoPoint a, GeoPoint b) {
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLng = rad(b.longitude - a.longitude);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) *
          math.cos(rad(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * _earthRadius * math.asin(math.min(1, math.sqrt(h)));
}

/// Distancia de [from] a cada sucursal con coordenadas, por id.
Map<int, double> distancesFrom(GeoPoint from, List<Branch> branches) => {
  for (final branch in branches)
    if (branch.location case final location?)
      branch.id: distanceInMeters(from, location),
};

/// La sucursal más cercana según [distances]; `null` si no hay ninguna.
/// Ante un empate gana la que llega primero en la lista.
Branch? nearestBranch(List<Branch> branches, Map<int, double> distances) {
  Branch? nearest;
  double? best;
  for (final branch in branches) {
    final distance = distances[branch.id];
    if (distance == null) continue;
    if (best == null || distance < best) {
      nearest = branch;
      best = distance;
    }
  }
  return nearest;
}

/// Resultado de ubicar al cliente respecto a las sucursales con coordenadas.
/// Solo vive en memoria: nunca se guarda ni se envía.
class LocatedBranches {
  const LocatedBranches({required this.position, required this.distances});

  final GeoPoint position;
  final Map<int, double> distances;
}

/// Distancias desde la ubicación del teléfono (RF-37). Solo pregunta la
/// ubicación si al menos una sucursal tiene coordenadas. La ubicación no se
/// guarda ni se envía.
class LocateBranchesUseCase {
  const LocateBranchesUseCase(this._location);

  final LocationProvider _location;

  /// `null` si ninguna sucursal tiene coordenadas o no se pudo saber dónde
  /// está el teléfono.
  Future<LocatedBranches?> call(List<Branch> branches) async {
    final hasLocated = branches.any((b) => b.location != null);
    if (!hasLocated) return null;
    return locateNow(branches);
  }

  /// Solicita la posición actual al usuario bajo demanda (p. ej. botón
  /// «Mi ubicación») y recalcula las distancias a [branches].
  Future<LocatedBranches?> locateNow(List<Branch> branches) async {
    final position = await _location.currentPosition();
    if (position == null) return null;
    return LocatedBranches(
      position: position,
      distances: distancesFrom(position, branches),
    );
  }

  /// Lecturas más precisas tras [call] o [locateNow]: cada una recalcula las
  /// distancias a [branches]. Termina sola cuando hay buena precisión o se
  /// agota el tiempo.
  Stream<LocatedBranches> refine(List<Branch> branches) =>
      _location.refinedPositions().map(
        (position) => LocatedBranches(
          position: position,
          distances: distancesFrom(position, branches),
        ),
      );
}
