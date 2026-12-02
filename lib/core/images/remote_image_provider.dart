import 'package:flutter/widgets.dart';

/// Contrato para resolver una URL pública en un [ImageProvider] (con caché en
/// disco en producción o un doble sin red en pruebas).
abstract interface class RemoteImageProvider {
  ImageProvider resolve(String url, {int? cacheWidth, int? cacheHeight});
}
