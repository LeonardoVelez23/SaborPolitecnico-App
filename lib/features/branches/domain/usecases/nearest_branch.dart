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

/// Distancias desde la ubicación del teléfono (RF-37). Solo pregunta la
/// ubicación si hay al menos dos sucursales con coordenadas: con una o
/// ninguna no hay nada que decidir. La ubicación no se guarda ni se envía.
class LocateBranchesUseCase {
  const LocateBranchesUseCase(this._location);

  final LocationProvider _location;

  /// `null` si no aplica o no se pudo saber dónde está el teléfono.
  Future<Map<int, double>?> call(List<Branch> branches) async {
    final located = branches.where((b) => b.location != null).length;
    if (located < 2) return null;
    final position = await _location.currentPosition();
    if (position == null) return null;
    return distancesFrom(position, branches);
  }
}
