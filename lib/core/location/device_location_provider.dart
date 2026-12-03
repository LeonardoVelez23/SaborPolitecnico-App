import 'dart:async';

import 'package:sabor_politecnico/core/location/geolocator_position_source.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/location/position_source.dart';

/// [LocationProvider] en dos fases:
///
/// 1. [currentPosition]: respuesta rápida (última conocida o lectura
///    aproximada) para no bloquear la pantalla.
/// 2. [refinedPositions]: escucha el GPS en alta precisión hasta una lectura
///    de [goodAccuracy] metros o menos, o hasta [refineTimeout]; luego deja
///    de escuchar (batería). Si no llega una buena, la aproximada se queda.
class DeviceLocationProvider implements LocationProvider {
  DeviceLocationProvider({
    PositionSource? source,
    this.timeLimit = const Duration(seconds: 5),
    this.refineTimeout = const Duration(seconds: 10),
    this.goodAccuracy = 50,
  }) : _source = source ?? const GeolocatorPositionSource();

  final PositionSource _source;
  final Duration timeLimit;
  final Duration refineTimeout;

  /// Precisión (metros) a partir de la cual se deja de refinar.
  final double goodAccuracy;

  @override
  Future<GeoPoint?> currentPosition() async {
    try {
      if (!await _source.isServiceEnabled()) return null;
      // Negado (o negado para siempre): no se insiste.
      if (!await _source.ensurePermission()) return null;
      final reading =
          await _safe(_source.lastKnown) ??
          await _safe(() => _source.approximate(timeLimit));
      return reading == null
          ? null
          : GeoPoint(reading.latitude, reading.longitude);
    } on Exception {
      return null;
    }
  }

  @override
  Stream<GeoPoint> refinedPositions() async* {
    final StreamIterator<GeoReading> readings;
    try {
      if (!await _source.isServiceEnabled()) return;
      if (!await _source.hasPermission()) return;
      if (await _source.isReducedAccuracy()) {
        await _source.requestFullAccuracy();
      }
      readings = StreamIterator(_source.preciseStream());
    } on Exception {
      return;
    }
    final clock = Stopwatch()..start();
    var best = double.infinity;
    try {
      while (true) {
        final left = refineTimeout - clock.elapsed;
        if (left <= Duration.zero) break;
        final has = await readings.moveNext().timeout(
          left,
          onTimeout: () => false,
        );
        if (!has) break;
        final reading = readings.current;
        if (reading.accuracy < best) {
          best = reading.accuracy;
          yield GeoPoint(reading.latitude, reading.longitude);
        }
        if (best <= goodAccuracy) break;
      }
    } on Exception {
      // Se queda con lo que ya se emitió.
    } finally {
      unawaited(readings.cancel());
    }
  }

  Future<GeoReading?> _safe(Future<GeoReading?> Function() read) async {
    try {
      return await read();
    } on Exception {
      return null;
    }
  }
}
