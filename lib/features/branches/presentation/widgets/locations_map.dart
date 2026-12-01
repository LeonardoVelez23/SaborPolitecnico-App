import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/open_directions.dart';

/// Atenuación suave de las teselas claras de OpenStreetMap en modo oscuro
/// (reduce el brillo sin invertir colores ni perder legibilidad).
const ColorFilter _darkTileColorFilter = ColorFilter.matrix(<double>[
  0.72, 0, 0, 0, 0, // R
  0, 0.74, 0, 0, 0, // G
  0, 0, 0.72, 0, 0, // B
  0, 0, 0, 1, 0, // A
]);

/// Mapa de locales con OpenStreetMap (`flutter_map`).
///
/// Solo dibuja marcadores para sucursales con coordenadas válidas. Si falla la
/// carga de teselas (sin conexión), muestra un aviso discreto sobre el mapa
/// manteniendo marcadores y atribución visibles.
class LocationsMap extends StatefulWidget {
  const LocationsMap({
    required this.controller,
    required this.locatedBranches,
    required this.onMarkerTap,
    this.userLocation,
    this.nearestBranchId,
    this.focusedBranchId,
    this.tileProvider,
    this.showTiles = true,
    this.launchUri = defaultExternalLauncher,
    super.key,
  });

  final MapController controller;
  final List<Branch> locatedBranches;
  final ValueChanged<Branch> onMarkerTap;
  final GeoPoint? userLocation;
  final int? nearestBranchId;
  final int? focusedBranchId;
  final TileProvider? tileProvider;
  final bool showTiles;
  final ExternalUriLauncher launchUri;

  @override
  State<LocationsMap> createState() => _LocationsMapState();
}

class _LocationsMapState extends State<LocationsMap> {
  bool _tilesOffline = false;

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (_tilesOffline || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tilesOffline) {
        setState(() => _tilesOffline = true);
      }
    });
  }

  MapOptions _buildOptions(AppPalette colors) {
    final points = [
      for (final branch in widget.locatedBranches)
        LatLng(branch.latitud!, branch.longitud!),
    ];

    final nearest = widget.nearestBranchId == null
        ? null
        : widget.locatedBranches
              .where((b) => b.id == widget.nearestBranchId)
              .firstOrNull;

    // Con ubicación y sucursal más cercana: centrar en la más cercana.
    if (nearest != null) {
      return MapOptions(
        initialCenter: LatLng(nearest.latitud!, nearest.longitud!),
        initialZoom: MapConstants.defaultZoom,
        minZoom: MapConstants.minZoom,
        maxZoom: MapConstants.maxZoom,
        backgroundColor: colors.bgTertiary,
      );
    }

    // Sin permiso/ubicación y varias sucursales: encuadrar todas.
    if (points.length >= 2) {
      return MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.all(40),
          maxZoom: MapConstants.fitMaxZoom,
        ),
        minZoom: MapConstants.minZoom,
        maxZoom: MapConstants.maxZoom,
        backgroundColor: colors.bgTertiary,
      );
    }

    if (points.length == 1) {
      return MapOptions(
        initialCenter: points.single,
        initialZoom: MapConstants.defaultZoom,
        minZoom: MapConstants.minZoom,
        maxZoom: MapConstants.maxZoom,
        backgroundColor: colors.bgTertiary,
      );
    }

    final user = widget.userLocation;
    return MapOptions(
      initialCenter: user != null
          ? LatLng(user.latitude, user.longitude)
          : const LatLng(
              MapConstants.fallbackLatitude,
              MapConstants.fallbackLongitude,
            ),
      initialZoom: MapConstants.defaultZoom,
      minZoom: MapConstants.minZoom,
      maxZoom: MapConstants.maxZoom,
      backgroundColor: colors.bgTertiary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    // Dibuja al final la más cercana y la enfocada para que queden encima.
    final orderedBranches = [...widget.locatedBranches]
      ..sort((a, b) {
        int priority(Branch branch) {
          if (branch.id == widget.focusedBranchId) return 2;
          if (branch.id == widget.nearestBranchId) return 1;
          return 0;
        }

        return priority(a).compareTo(priority(b));
      });

    Widget? tileLayer;
    if (widget.showTiles) {
      final rawLayer = TileLayer(
        urlTemplate: MapConstants.tileUrl,
        userAgentPackageName: MapConstants.userAgentPackageName,
        tileProvider: widget.tileProvider,
        maxNativeZoom: MapConstants.maxZoom.toInt(),
        tileDisplay: disableAnimations
            ? const TileDisplay.instantaneous()
            : const TileDisplay.fadeIn(),
        errorTileCallback: _onTileError,
      );
      tileLayer = isDark
          ? ColorFiltered(colorFilter: _darkTileColorFilter, child: rawLayer)
          : rawLayer;
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: widget.controller,
          options: _buildOptions(colors),
          children: [
            ?tileLayer,
            if (widget.userLocation case final user?)
              MarkerLayer(
                markers: [
                  Marker(
                    key: const Key('user_location_marker'),
                    point: LatLng(user.latitude, user.longitude),
                    width: 32,
                    height: 32,
                    child: _UserLocationDot(colors: colors),
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                for (final branch in orderedBranches)
                  Marker(
                    key: Key('location_marker_${branch.id}'),
                    point: LatLng(branch.latitud!, branch.longitud!),
                    width: 48,
                    height: 48,
                    child: _BranchPin(
                      branch: branch,
                      isNearest: branch.id == widget.nearestBranchId,
                      isFocused: branch.id == widget.focusedBranchId,
                      onTap: () => widget.onMarkerTap(branch),
                    ),
                  ),
              ],
            ),
            SimpleAttributionLayer.singleLink(
              text: MapConstants.attributionText,
              onTap: () => widget.launchUri(MapConstants.attributionUri),
              backgroundColor: colors.bgSecondary.withValues(alpha: 0.92),
              foregroundColor: colors.textPrimary,
            ),
          ],
        ),
        if (_tilesOffline)
          Positioned(
            top: 8,
            left: 8,
            child: DecoratedBox(
              key: const Key('locations_map_offline'),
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
                    Icon(Icons.wifi_off, size: 16, color: colors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      context.l10n.locationsMapOffline,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _UserLocationDot extends StatelessWidget {
  const _UserLocationDot({required this.colors});

  final AppPalette colors;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: colors.infoMuted,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: colors.info,
            shape: BoxShape.circle,
            border: Border.all(color: colors.bgSecondary, width: 2.5),
          ),
        ),
      ),
    ),
  );
}

class _BranchPin extends StatelessWidget {
  const _BranchPin({
    required this.branch,
    required this.isNearest,
    required this.isFocused,
    required this.onTap,
  });

  final Branch branch;
  final bool isNearest;
  final bool isFocused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = isNearest ? colors.highlight : colors.accent;
    final iconColor = isNearest ? colors.onHighlight : colors.onAccent;
    final size = isFocused || isNearest ? 38.0 : 32.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.bgSecondary,
              width: isFocused ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.textPrimary.withValues(alpha: 0.25),
                blurRadius: isFocused ? 6 : 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            isNearest ? Icons.star : Icons.storefront,
            size: isFocused || isNearest ? 20 : 16,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
