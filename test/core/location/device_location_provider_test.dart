import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/location/device_location_provider.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/location/position_source.dart';

class _FakeSource implements PositionSource {
  bool enabled = true;
  bool granted = true;
  bool reduced = false;
  GeoReading? last;
  GeoReading? approx;
  int fullAccuracyRequests = 0;
  bool cancelled = false;
  late final StreamController<GeoReading> precise = StreamController(
    onCancel: () => cancelled = true,
  );

  @override
  Future<bool> isServiceEnabled() async => enabled;
  @override
  Future<bool> ensurePermission() async => granted;
  @override
  Future<bool> hasPermission() async => granted;
  @override
  Future<GeoReading?> lastKnown() async => last;
  @override
  Future<GeoReading?> approximate(Duration timeLimit) async => approx;
  @override
  Stream<GeoReading> preciseStream() => precise.stream;
  @override
  Future<bool> isReducedAccuracy() async => reduced;
  @override
  Future<void> requestFullAccuracy() async => fullAccuracyRequests++;
}

void main() {
  late _FakeSource source;
  DeviceLocationProvider provider({Duration? refine}) => DeviceLocationProvider(
    source: source,
    refineTimeout: refine ?? const Duration(milliseconds: 200),
  );

  setUp(() => source = _FakeSource());

  test(
    'currentPosition usa la última conocida y si no la aproximada',
    () async {
      source.approx = const GeoReading(1, 2, 3000);
      expect(await provider().currentPosition(), const GeoPoint(1, 2));
      source.last = const GeoReading(5, 6, 900);
      expect(await provider().currentPosition(), const GeoPoint(5, 6));
    },
  );

  test('sin permiso o sin servicio no devuelve nada', () async {
    source.granted = false;
    expect(await provider().currentPosition(), isNull);
    expect(await provider().refinedPositions().toList(), isEmpty);
    source.granted = true;
    source.enabled = false;
    expect(await provider().currentPosition(), isNull);
  });

  test(
    'refina: emite mejoras y se detiene con ≤ 50 m cancelando el GPS',
    () async {
      final received = <GeoPoint>[];
      final done = provider().refinedPositions().forEach(received.add);
      source.precise
        ..add(const GeoReading(1, 1, 400))
        ..add(const GeoReading(1, 1.5, 900)) // peor: se ignora
        ..add(const GeoReading(2, 2, 30))
        ..add(const GeoReading(3, 3, 5)); // ya no se escucha
      await done;

      expect(received, const [GeoPoint(1, 1), GeoPoint(2, 2)]);
      await Future<void>.delayed(Duration.zero);
      expect(source.cancelled, isTrue);
    },
  );

  test(
    'sin lectura buena a tiempo termina y cancela (se queda la aproximada)',
    () async {
      final received = await (() async {
        final list = <GeoPoint>[];
        final done = provider().refinedPositions().forEach(list.add);
        source.precise.add(const GeoReading(1, 1, 400));
        await done;
        return list;
      })();

      expect(received, const [GeoPoint(1, 1)]);
      await Future<void>.delayed(Duration.zero);
      expect(source.cancelled, isTrue);
    },
  );

  test('sin ninguna lectura termina vacío por tiempo', () async {
    expect(await provider().refinedPositions().toList(), isEmpty);
    await Future<void>.delayed(Duration.zero);
    expect(source.cancelled, isTrue);
  });

  test('iOS con precisión reducida pide precisión temporal', () async {
    source.reduced = true;
    await provider().refinedPositions().toList();
    expect(source.fullAccuracyRequests, 1);
  });

  test('cancelar la escucha cancela el GPS', () async {
    final sub = provider(
      refine: const Duration(seconds: 5),
    ).refinedPositions().listen((_) {});
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await sub.cancel();
    await Future<void>.delayed(Duration.zero);
    expect(source.cancelled, isTrue);
  });
}
