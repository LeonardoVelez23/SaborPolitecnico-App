import 'package:sabor_politecnico/core/location/location_provider.dart';

/// Ubicación del teléfono simulada: una lectura rápida y luego las
/// [refined] (cada vez más precisas).
class FakeLocationProvider implements LocationProvider {
  FakeLocationProvider([this.position, this.refined = const []]);

  GeoPoint? position;
  final List<GeoPoint> refined;
  int calls = 0;

  @override
  Future<GeoPoint?> currentPosition() async {
    calls++;
    return position;
  }

  @override
  Stream<GeoPoint> refinedPositions() => Stream.fromIterable(refined);
}
