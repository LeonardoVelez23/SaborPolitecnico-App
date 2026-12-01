import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

/// Grupo de una o más sucursales cercanas proyectadas en el mapa.
class LocationCluster extends Equatable {
  const LocationCluster({
    required this.branches,
    required this.latitude,
    required this.longitude,
  });

  final List<Branch> branches;
  final double latitude;
  final double longitude;

  bool get isCluster => branches.length > 1;
  int get count => branches.length;
  Branch get single => branches.single;

  @override
  List<Object?> get props => [branches, latitude, longitude];
}

/// Agrupa sucursales cercanas según su distancia en píxeles en proyección
/// Web Mercator (EPSG:3857) al nivel de [zoom] actual.
///
/// - A partir de [disableAtZoom] (por defecto 15), no agrupa para que cada pin
///   muestre su marcador y etiqueta individual.
/// - Con pocos locales bien separados no forma grupos innecesarios.
List<LocationCluster> clusterBranches(
  List<Branch> branches, {
  required double zoom,
  double cellSizePx = 56.0,
  double disableAtZoom = 15.0,
}) {
  final located = [
    for (final b in branches)
      if (b.latitud != null && b.longitud != null) b,
  ];
  if (located.isEmpty) return const [];

  if (located.length == 1 || zoom >= disableAtZoom || cellSizePx <= 0) {
    return [
      for (final b in located)
        LocationCluster(
          branches: [b],
          latitude: b.latitud!,
          longitude: b.longitud!,
        ),
    ];
  }

  final worldSize = 256.0 * math.pow(2.0, zoom);
  final radiusSq = cellSizePx * cellSizePx;
  final buckets = <_MutableCluster>[];

  for (final branch in located) {
    final (px, py) = _projectMercator(
      branch.latitud!,
      branch.longitud!,
      worldSize,
    );
    _MutableCluster? target;
    for (final bucket in buckets) {
      final dx = bucket.centerPx - px;
      final dy = bucket.centerPy - py;
      if (dx * dx + dy * dy <= radiusSq) {
        target = bucket;
        break;
      }
    }
    if (target != null) {
      target.add(branch, px, py);
    } else {
      buckets.add(_MutableCluster(branch, px, py));
    }
  }

  return [
    for (final bucket in buckets) bucket.toCluster(),
  ];
}

class _MutableCluster {
  _MutableCluster(Branch first, double px, double py)
    : _branches = [first],
      _sumPx = px,
      _sumPy = py,
      _sumLat = first.latitud!,
      _sumLng = first.longitud!;

  final List<Branch> _branches;
  double _sumPx;
  double _sumPy;
  double _sumLat;
  double _sumLng;

  double get centerPx => _sumPx / _branches.length;
  double get centerPy => _sumPy / _branches.length;

  void add(Branch branch, double px, double py) {
    _branches.add(branch);
    _sumPx += px;
    _sumPy += py;
    _sumLat += branch.latitud!;
    _sumLng += branch.longitud!;
  }

  LocationCluster toCluster() => LocationCluster(
    branches: List.unmodifiable(_branches),
    latitude: _sumLat / _branches.length,
    longitude: _sumLng / _branches.length,
  );
}

(double, double) _projectMercator(
  double latitude,
  double longitude,
  double worldSize,
) {
  final clampedLat = latitude.clamp(-85.05112878, 85.05112878);
  final latRad = clampedLat * math.pi / 180.0;
  final x = (longitude + 180.0) / 360.0 * worldSize;
  final y =
      (1.0 - math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
      2.0 *
      worldSize;
  return (x, y);
}
