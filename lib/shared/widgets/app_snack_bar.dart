import 'package:flutter/material.dart';

/// Punto único para mostrar avisos (SnackBar) en la app.
///
/// Todos desaparecen solos a los [displayDuration], tengan o no acción
/// (en Flutter 3.44 un aviso con acción es persistente por defecto). Con un
/// lector de pantalla activo (`accessibleNavigation`) Flutter lo mantiene
/// visible hasta que se cierre, y eso se respeta. Mostrar uno nuevo oculta el
/// actual para que no se apilen.
abstract final class AppSnackBar {
  /// Tiempo que un aviso permanece en pantalla.
  static const displayDuration = Duration(seconds: 3);

  /// Construye el aviso con la duración estándar y sin persistencia.
  static SnackBar build({required Widget content, SnackBarAction? action}) =>
      SnackBar(
        content: content,
        action: action,
        duration: displayDuration,
        persist: false,
      );
}

extension AppSnackBarMessenger on ScaffoldMessengerState {
  /// Muestra un aviso estándar, reemplazando el que hubiera.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar({
    required Widget content,
    SnackBarAction? action,
  }) {
    hideCurrentSnackBar();
    return showSnackBar(AppSnackBar.build(content: content, action: action));
  }
}
