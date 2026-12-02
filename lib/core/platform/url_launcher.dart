import 'package:url_launcher/url_launcher.dart' as plugin;

/// Abstracción sobre `url_launcher` para abrir enlaces externos o una pestaña
/// del navegador dentro de la app (Custom Tabs / SFSafariViewController).
abstract interface class UrlLauncher {
  /// Abre [url] en una aplicación externa (tienda, mapas, navegador).
  Future<bool> openExternal(Uri url);

  /// Abre [url] en una pestaña del navegador dentro de la app (nunca webview).
  Future<bool> openInAppBrowser(Uri url);

  /// Cierra la pestaña abierta dentro de la app, si hay alguna.
  Future<void> closeInAppBrowser();
}

/// Implementación del dispositivo sobre `package:url_launcher`.
class DeviceUrlLauncher implements UrlLauncher {
  const DeviceUrlLauncher();

  @override
  Future<bool> openExternal(Uri url) async {
    try {
      return await plugin.launchUrl(
        url,
        mode: plugin.LaunchMode.externalApplication,
      );
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> openInAppBrowser(Uri url) =>
      plugin.launchUrl(url, mode: plugin.LaunchMode.inAppBrowserView);

  @override
  Future<void> closeInAppBrowser() async {
    try {
      await plugin.closeInAppWebView();
    } on Object {
      // Nada abierto o no soportado en la plataforma.
    }
  }
}

/// No abre enlaces (tests).
class NoopUrlLauncher implements UrlLauncher {
  const NoopUrlLauncher();

  @override
  Future<bool> openExternal(Uri url) async => false;

  @override
  Future<bool> openInAppBrowser(Uri url) async => false;

  @override
  Future<void> closeInAppBrowser() async {}
}
