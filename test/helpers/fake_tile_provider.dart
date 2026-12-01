import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';

/// Proveedor de teselas falso para pruebas: devuelve una imagen transparente
/// de 1×1 en memoria sin realizar ninguna petición de red.
class FakeTileProvider extends TileProvider {
  FakeTileProvider();

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(TileProvider.transparentImage);
}

/// Proveedor de teselas que siempre falla (simula mapa sin conexión en tests).
class FailingTileProvider extends TileProvider {
  FailingTileProvider();

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      const _FailingImageProvider();
}

class _FailingImageProvider extends ImageProvider<_FailingImageProvider> {
  const _FailingImageProvider();

  @override
  Future<_FailingImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _FailingImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(Exception('offline')).then((_) => _never()),
  );

  static ImageInfo _never() => ImageInfo(image: _neverImage());
  static ui.Image _neverImage() => throw StateError('unreachable');
}
