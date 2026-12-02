import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sabor_politecnico/core/platform/url_launcher.dart';

/// Abre la página de pago; devuelve false si no se pudo abrir.
typedef OpenPaymentPage = Future<bool> Function(Uri url);

const UrlLauncher _defaultUrlLauncher = DeviceUrlLauncher();

/// Pestaña del navegador dentro de la app (Chrome Custom Tabs en Android,
/// SFSafariViewController en iOS). No es un webview: la app no puede leer
/// lo que se escribe, como exige Payphone. Al terminar, la página de
/// retorno del backend vuelve a la app con `saborpolitecnico://app/pedidos/<id>`.
Future<bool> openPaymentPage(Uri url) =>
    _defaultUrlLauncher.openInAppBrowser(url);

/// Cierra la página de pago al volver a la app (en iOS la pestaña de
/// Safari queda encima; en Android la cierra `singleTask`).
typedef ClosePaymentPage = Future<void> Function();

Future<void> closePaymentPage() => _defaultUrlLauncher.closeInAppBrowser();

/// Vuelta a la app después de pagar:
/// - Por el enlace `…/pedidos/<id>/pago` de la página de retorno de
///   Payphone: cierra la pestaña de pago y avisa con [onReturn] (el shell
///   recarga Mis pedidos). El router abre el resultado del pago.
/// - Cerrando la pestaña (Android): al volver a primer plano avisa con
///   [onResume]; el shell abre el resultado si había un pago en curso.
class PaymentReturnListener extends StatefulWidget {
  const PaymentReturnListener({
    required this.child,
    required this.onReturn,
    this.onResume,
    this.closePage = closePaymentPage,
    super.key,
  });

  final Widget child;
  final VoidCallback onReturn;
  final VoidCallback? onResume;
  final ClosePaymentPage closePage;

  @override
  State<PaymentReturnListener> createState() => _PaymentReturnListenerState();
}

class _PaymentReturnListenerState extends State<PaymentReturnListener>
    with WidgetsBindingObserver {
  bool _wentToBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) {
    if (routeInformation.uri.path.startsWith('/pedidos/')) {
      unawaited(widget.closePage());
      widget.onReturn();
    }
    // false: que el router también la procese y abra el pedido.
    return Future.value(false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _wentToBackground = true;
      case AppLifecycleState.resumed when _wentToBackground:
        _wentToBackground = false;
        widget.onResume?.call();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
