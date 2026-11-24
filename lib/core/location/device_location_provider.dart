import 'package:geolocator/geolocator.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';

/// [LocationProvider] con `geolocator`: precisión baja (basta para elegir
/// la sucursal más cercana) y un tiempo límite; si no llega a tiempo, usa
/// la última posición conocida.
class DeviceLocationProvider implements LocationProvider {
  DeviceLocationProvider({this.timeLimit = const Duration(seconds: 5)});

  final Duration timeLimit;

  @override
  Future<GeoPoint?> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      // Negado (o negado para siempre): no se insiste.
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return null;
      }
      final position = await _current() ?? await _lastKnown();
      return position == null
          ? null
          : GeoPoint(position.latitude, position.longitude);
    } on Exception {
      return null;
    }
  }

  Future<Position?> _current() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: timeLimit,
        ),
      );
    } on Exception {
      return null;
    }
  }

  Future<Position?> _lastKnown() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } on Exception {
      return null;
    }
  }
}
