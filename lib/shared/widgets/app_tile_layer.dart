import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';

/// Atenuación suave de las teselas claras de OpenStreetMap en modo oscuro
/// (misma que la pantalla Locales).
const ColorFilter _darkTileColorFilter = ColorFilter.matrix(<double>[
  0.72, 0, 0, 0, 0, // R
  0, 0.74, 0, 0, 0, // G
  0, 0, 0.72, 0, 0, // B
  0, 0, 0, 1, 0, // A
]);

/// Capa de teselas con la URL y el `User-Agent` de [MapConstants] y la
/// atenuación del modo oscuro. [tileProvider] viene inyectado (en pruebas, uno
/// sin red).
class AppTileLayer extends StatelessWidget {
  const AppTileLayer({this.tileProvider, this.onTileError, super.key});

  final TileProvider? tileProvider;
  final ErrorTileCallBack? onTileError;

  @override
  Widget build(BuildContext context) {
    final layer = TileLayer(
      urlTemplate: MapConstants.tileUrl,
      userAgentPackageName: MapConstants.userAgentPackageName,
      tileProvider: tileProvider,
      maxNativeZoom: MapConstants.maxZoom.toInt(),
      tileDisplay: MediaQuery.disableAnimationsOf(context)
          ? const TileDisplay.instantaneous()
          : const TileDisplay.fadeIn(),
      errorTileCallback: onTileError,
    );
    return Theme.of(context).brightness == Brightness.dark
        ? ColorFiltered(colorFilter: _darkTileColorFilter, child: layer)
        : layer;
  }
}
