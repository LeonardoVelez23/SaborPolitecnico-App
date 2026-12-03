import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/shared/widgets/app_tile_layer.dart';

/// Mapa para elegir una ubicación: un marcador que se mueve al tocar el
/// mapa. [point] lo manda el formulario (campos de texto o GPS) y [onPick]
/// avisa del toque. Mismas teselas y atribución que la pantalla Locales.
class LocationPicker extends StatefulWidget {
  const LocationPicker({
    required this.point,
    required this.onPick,
    required this.openUrl,
    this.tileProvider,
    this.height = 280,
    super.key,
  });

  final GeoPoint? point;
  final ValueChanged<GeoPoint> onPick;

  /// Abre la página de derechos del mapa (atribución).
  final Future<bool> Function(Uri url) openUrl;
  final TileProvider? tileProvider;
  final double height;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _controller = MapController();
  GeoPoint? _tapped;
  bool _tilesOffline = false;

  @override
  void didUpdateWidget(LocationPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final point = widget.point;
    if (point == null || point == oldWidget.point) return;
    // El toque ya está donde el dedo lo puso: no se mueve la cámara.
    if (point == _tapped) {
      _tapped = null;
      return;
    }
    final zoom = _controller.camera.zoom;
    _controller.move(
      LatLng(point.latitude, point.longitude),
      zoom < 16 ? 16 : zoom,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (_tilesOffline || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tilesOffline) setState(() => _tilesOffline = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final point = widget.point;
    final center = point == null
        ? const LatLng(
            MapConstants.fallbackLatitude,
            MapConstants.fallbackLongitude,
          )
        : LatLng(point.latitude, point.longitude);
    return Semantics(
      label: l10n.platformLocationMapSemantics,
      container: true,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            key: const Key('location_picker'),
            height: widget.height,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: point == null ? MapConstants.defaultZoom : 16,
                    minZoom: MapConstants.minZoom,
                    maxZoom: MapConstants.maxZoom,
                    backgroundColor: colors.bgTertiary,
                    onTap: (_, latLng) {
                      final picked = GeoPoint(
                        latLng.latitude,
                        latLng.longitude,
                      );
                      _tapped = picked;
                      widget.onPick(picked);
                    },
                  ),
                  children: [
                    AppTileLayer(
                      tileProvider: widget.tileProvider,
                      onTileError: _onTileError,
                    ),
                    if (point != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            key: const Key('picker_marker'),
                            point: LatLng(point.latitude, point.longitude),
                            width: 48,
                            height: 48,
                            alignment: Alignment.topCenter,
                            child: Icon(
                              Icons.location_on,
                              size: 48,
                              color: colors.highlight,
                              semanticLabel:
                                  l10n.platformLocationMarkerSemantics,
                            ),
                          ),
                        ],
                      ),
                    SimpleAttributionLayer.singleLink(
                      text: MapConstants.attributionText,
                      onTap: () => widget.openUrl(MapConstants.attributionUri),
                      alignment: Alignment.bottomRight,
                      backgroundColor: colors.bgSecondary.withValues(
                        alpha: 0.92,
                      ),
                      foregroundColor: colors.textPrimary,
                    ),
                  ],
                ),
                if (_tilesOffline)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: DecoratedBox(
                      key: const Key('location_picker_offline'),
                      decoration: BoxDecoration(
                        color: colors.bgSecondary.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: colors.border),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.wifi_off,
                              size: 16,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.locationsMapOffline,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
