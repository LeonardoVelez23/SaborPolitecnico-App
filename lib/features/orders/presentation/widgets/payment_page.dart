import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre la página de pago; devuelve false si no se pudo abrir.
typedef OpenPaymentPage = Future<bool> Function(Uri url);

/// Pestaña del navegador dentro de la app (Chrome Custom Tabs en Android,
/// SFSafariViewController en iOS). No es un webview: la app no puede leer
/// lo que se escribe, como exige Payphone. Al terminar, la página de
/// retorno del backend vuelve a la app con `saborpolitecnico://app/pedidos/<id>`.
Future<bool> openPaymentPage(Uri url) =>
    launchUrl(url, mode: LaunchMode.inAppBrowserView);

/// Cierra la página de pago al volver a la app (en iOS la pestaña de
/// Safari queda encima; en Android la cierra `singleTask`).
typedef ClosePaymentPage = Future<void> Function();

Future<void> closePaymentPage() async {
  try {
    await closeInAppWebView();
  } on Object {
    // Nada abierto o no soportado en la plataforma.
  }
}

/// Escucha los enlaces `…/pedidos/<id>` con los que la página de retorno
/// de Payphone vuelve a la app: cierra la pestaña de pago y avisa con
/// [onReturn] (el shell recarga Mis pedidos). El router sigue manejando
/// la navegación.
class PaymentReturnListener extends StatefulWidget {
  const PaymentReturnListener({
    required this.child,
    required this.onReturn,
    this.closePage = closePaymentPage,
    super.key,
  });

  final Widget child;
  final VoidCallback onReturn;
  final ClosePaymentPage closePage;

  @override
  State<PaymentReturnListener> createState() => _PaymentReturnListenerState();
}

class _PaymentReturnListenerState extends State<PaymentReturnListener>
    with WidgetsBindingObserver {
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
  Widget build(BuildContext context) => widget.child;
}
