import 'package:geolocator/geolocator.dart';
import 'package:sabor_politecnico/core/location/position_source.dart';

/// [PositionSource] con `geolocator`. Es la única clase que lo usa.
class GeolocatorPositionSource implements PositionSource {
  const GeolocatorPositionSource();

  /// Clave de `NSLocationTemporaryUsageDescriptionDictionary` en `Info.plist`.
  static const purposeKey = 'ExactDistance';

  static GeoReading _reading(Position p) =>
      GeoReading(p.latitude, p.longitude, p.accuracy);

  @override
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  static bool _granted(LocationPermission p) =>
      p == LocationPermission.whileInUse || p == LocationPermission.always;

  @override
  Future<bool> hasPermission() async =>
      _granted(await Geolocator.checkPermission());

  @override
  Future<bool> ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _granted(permission);
  }

  @override
  Future<GeoReading?> lastKnown() async {
    final p = await Geolocator.getLastKnownPosition();
    return p == null ? null : _reading(p);
  }

  @override
  Future<GeoReading?> approximate(Duration timeLimit) async {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: timeLimit,
      ),
    );
    return _reading(p);
  }

  @override
  Stream<GeoReading> preciseStream() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  ).map(_reading);

  @override
  Future<bool> isReducedAccuracy() async =>
      await Geolocator.getLocationAccuracy() == LocationAccuracyStatus.reduced;

  @override
  Future<void> requestFullAccuracy() =>
      Geolocator.requestTemporaryFullAccuracy(purposeKey: purposeKey);
}
