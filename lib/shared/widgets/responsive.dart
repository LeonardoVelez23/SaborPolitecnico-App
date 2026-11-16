import 'package:flutter/widgets.dart';

/// Anchos máximos del contenido. En tabletas y en horizontal el texto, las
/// tarjetas y los formularios no se estiran de borde a borde: se centran.
abstract final class ContentWidth {
  /// Listas y detalles (menú, pedidos, perfil...).
  static const double list = 720;

  /// Formularios (registro, contraseña, editar perfil...).
  static const double form = 560;
}

extension ResponsivePadding on BuildContext {
  /// [padding] más el margen lateral que centra el contenido en
  /// [maxWidth]. Se usa como `padding` de la lista: así se sigue
  /// desplazando desde cualquier punto de la pantalla.
  EdgeInsets centered(
    EdgeInsets padding, {
    double maxWidth = ContentWidth.list,
  }) {
    final extra = (MediaQuery.sizeOf(this).width - maxWidth) / 2;
    if (extra <= 0) return padding;
    return padding.copyWith(
      left: padding.left + extra,
      right: padding.right + extra,
    );
  }
}
