import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:sabor_politecnico/core/images/remote_image_provider.dart';

/// Implementación de [RemoteImageProvider] respaldada por `cached_network_image`
/// con caché en disco y clave estable por URL.
///
/// Se compone exclusivamente en `lib/app/di/injection.dart`.
class CachedRemoteImageProvider implements RemoteImageProvider {
  const CachedRemoteImageProvider();

  @override
  ImageProvider resolve(String url, {int? cacheWidth, int? cacheHeight}) =>
      CachedNetworkImageProvider(
        url,
        cacheKey: url,
        maxWidth: cacheWidth,
        maxHeight: cacheHeight,
      );
}
