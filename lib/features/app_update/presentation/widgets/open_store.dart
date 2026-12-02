import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/core/constants/store_links.dart';
import 'package:sabor_politecnico/core/platform/url_launcher.dart';

/// Abre la ficha de la tienda; devuelve false si no se pudo.
typedef OpenStore = Future<bool> Function(Uri url);

const UrlLauncher _defaultUrlLauncher = DeviceUrlLauncher();

Future<bool> openStore(Uri url) => _defaultUrlLauncher.openExternal(url);

/// Ficha de la tienda de esta plataforma, o `null` si no hay (iOS por ahora).
Uri? storeUrlFor(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS when StoreLinks.appStore.isNotEmpty => Uri.parse(
    StoreLinks.appStore,
  ),
  TargetPlatform.iOS => null,
  _ => StoreLinks.playStore,
};
