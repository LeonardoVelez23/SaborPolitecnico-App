import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/images/remote_image_provider.dart';

/// Doble de [RemoteImageProvider] para pruebas sin peticiones HTTP reales.
///
/// Usa una [ui.Image] sintética en memoria ([createTestImage]) para que la
/// decodificación ocurra dentro de la zona de prueba sin hilos nativos.
class FakeRemoteImageProvider implements RemoteImageProvider {
  FakeRemoteImageProvider({
    required this.image,
    this.failingUrls = const {},
    this.failAll = false,
    this.gate,
  });

  /// Crea un proveedor con una imagen de prueba lista para usarse en memoria.
  static Future<FakeRemoteImageProvider> create({
    Set<String> failingUrls = const {},
    bool failAll = false,
    Completer<void>? gate,
  }) async => FakeRemoteImageProvider(
    image: await createTestImage(width: 2, height: 2),
    failingUrls: failingUrls,
    failAll: failAll,
    gate: gate,
  );

  final ui.Image image;

  /// URLs que deben fallar.
  final Set<String> failingUrls;

  /// Si es `true`, cualquier URL falla al cargar.
  final bool failAll;

  /// Barrera opcional para retener la carga y probar el placeholder/fundido.
  final Completer<void>? gate;

  /// URLs pedidas durante la prueba.
  final List<String> requestedUrls = [];

  @override
  ImageProvider resolve(String url, {int? cacheWidth, int? cacheHeight}) {
    requestedUrls.add(url);
    if (failAll || failingUrls.contains(url)) {
      return _FailingUrlImageProvider(url);
    }
    if (gate != null) {
      return _GatedUrlImageProvider(url, image, gate!.future);
    }
    return _InMemoryUrlImageProvider(url, image);
  }
}

/// Proveedor con igualdad por valor según [url], igual que
/// `CachedNetworkImageProvider`, para verificar recargas sin parpadeo.
@immutable
class _InMemoryUrlImageProvider
    extends ImageProvider<_InMemoryUrlImageProvider> {
  const _InMemoryUrlImageProvider(this.url, this.image);

  final String url;
  final ui.Image image;

  @override
  Future<_InMemoryUrlImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _InMemoryUrlImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.value(ImageInfo(image: image.clone())),
  );

  @override
  bool operator ==(Object other) =>
      other is _InMemoryUrlImageProvider && other.url == url;

  @override
  int get hashCode => url.hashCode;
}

@immutable
class _GatedUrlImageProvider extends ImageProvider<_GatedUrlImageProvider> {
  const _GatedUrlImageProvider(this.url, this.image, this.gate);

  final String url;
  final ui.Image image;
  final Future<void> gate;

  @override
  Future<_GatedUrlImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _GatedUrlImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    gate.then((_) => ImageInfo(image: image.clone())),
  );

  @override
  bool operator ==(Object other) =>
      other is _GatedUrlImageProvider && other.url == url;

  @override
  int get hashCode => url.hashCode;
}

@immutable
class _FailingUrlImageProvider extends ImageProvider<_FailingUrlImageProvider> {
  const _FailingUrlImageProvider(this.url);

  final String url;

  @override
  Future<_FailingUrlImageProvider> obtainKey(
    ImageConfiguration configuration,
  ) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _FailingUrlImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(Exception('network error for $url')),
  );

  @override
  bool operator ==(Object other) =>
      other is _FailingUrlImageProvider && other.url == url;

  @override
  int get hashCode => url.hashCode;
}
