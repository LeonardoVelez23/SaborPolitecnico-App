import 'package:flutter/widgets.dart';
import 'package:sabor_politecnico/core/images/remote_image_provider.dart';

/// Propaga el [RemoteImageProvider] compuesto por DI a widgets compartidos
/// (como `ProductImage`) sin acoplarlos al localizador de servicios.
class RemoteImageProviderScope extends InheritedWidget {
  const RemoteImageProviderScope({
    required this.provider,
    required super.child,
    super.key,
  });

  final RemoteImageProvider provider;

  static RemoteImageProvider? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<RemoteImageProviderScope>()
      ?.provider;

  @override
  bool updateShouldNotify(RemoteImageProviderScope oldWidget) =>
      provider != oldWidget.provider;
}
