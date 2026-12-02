import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_schedule_status.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/locations_filter.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/marker_clusterer.dart';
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
/// Características:
/// - Marcadores con identidad (colores de marca, inicial del restaurante, tono
///   apagado si está cerrado, mayor tamaño y borde si está seleccionado, y
///   distintivo para el más cercano).
/// - Etiquetas con el nombre bajo el pin (cortadas a 18 caracteres con «…»):
///   todas con zoom ≥ 15, o solo el seleccionado y el más cercano con menos
///   zoom; excluidas de la semántica porque la lista ya expone toda la info.
/// - Agrupación por cuadrícula de píxeles al alejar el mapa.
/// - Aviso discreto si fallan las teselas sin conexión.
class LocationsMap extends StatefulWidget {
  const LocationsMap({
    required this.controller,
    required this.locatedBranches,
    required this.onMarkerTap,
    required this.onClusterTap,
    this.onMapTap,
    this.userLocation,
    this.nearestBranchId,
    this.selectedBranchId,
    this.tileProvider,
    this.showTiles = true,
    this.launchUri = defaultExternalLauncher,
    this.attributionAlignment = Alignment.bottomRight,
    this.now,
    super.key,
  });

  final MapController controller;
  final List<Branch> locatedBranches;
  final ValueChanged<Branch> onMarkerTap;
  final ValueChanged<LocationCluster> onClusterTap;
  final VoidCallback? onMapTap;
  final GeoPoint? userLocation;
  final int? nearestBranchId;
  final int? selectedBranchId;
  final TileProvider? tileProvider;
  final bool showTiles;
  final ExternalUriLauncher launchUri;
  final Alignment attributionAlignment;
  final DateTime? now;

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

    void handleTap(TapPosition tapPosition, LatLng point) =>
        widget.onMapTap?.call();

    // Con ubicación y sucursal más cercana: centrar en la más cercana.
    if (nearest != null) {
      return MapOptions(
        initialCenter: LatLng(nearest.latitud!, nearest.longitud!),
        initialZoom: MapConstants.defaultZoom,
        minZoom: MapConstants.minZoom,
        maxZoom: MapConstants.maxZoom,
        backgroundColor: colors.bgTertiary,
        onTap: handleTap,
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
        onTap: handleTap,
      );
    }

    if (points.length == 1) {
      return MapOptions(
        initialCenter: points.single,
        initialZoom: MapConstants.defaultZoom,
        minZoom: MapConstants.minZoom,
        maxZoom: MapConstants.maxZoom,
        backgroundColor: colors.bgTertiary,
        onTap: handleTap,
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
      onTap: handleTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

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
            _ClusteredBranchMarkersLayer(
              branches: widget.locatedBranches,
              nearestBranchId: widget.nearestBranchId,
              selectedBranchId: widget.selectedBranchId,
              onMarkerTap: widget.onMarkerTap,
              onClusterTap: widget.onClusterTap,
              now: widget.now,
            ),
            SimpleAttributionLayer.singleLink(
              text: MapConstants.attributionText,
              onTap: () => widget.launchUri(MapConstants.attributionUri),
              alignment: widget.attributionAlignment,
              backgroundColor: colors.bgSecondary.withValues(alpha: 0.92),
              foregroundColor: colors.textPrimary,
            ),
          ],
        ),
        if (_tilesOffline)
          Positioned(
            top: widget.attributionAlignment == Alignment.topLeft ? 32 : 8,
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

/// Capa reactiva a la cámara que agrupa marcadores cercanos al alejar y muestra
/// las etiquetas de nombre según el nivel de zoom actual.
class _ClusteredBranchMarkersLayer extends StatelessWidget {
  const _ClusteredBranchMarkersLayer({
    required this.branches,
    required this.nearestBranchId,
    required this.selectedBranchId,
    required this.onMarkerTap,
    required this.onClusterTap,
    this.now,
  });

  final List<Branch> branches;
  final int? nearestBranchId;
  final int? selectedBranchId;
  final ValueChanged<Branch> onMarkerTap;
  final ValueChanged<LocationCluster> onClusterTap;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final showAllLabels = camera.zoom >= MapConstants.labelZoomThreshold;

    final branchesPerRestaurant = <int, int>{};
    for (final b in branches) {
      branchesPerRestaurant.update(
        b.restauranteId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    final clusters = clusterBranches(
      branches,
      zoom: camera.zoom,
      cellSizePx: MapConstants.clusterCellSizePx,
      disableAtZoom: MapConstants.clusterDisableZoom,
    );

    // Dibuja al final el más cercano y el seleccionado para que queden encima.
    final orderedClusters = [...clusters]
      ..sort((a, b) {
        int priority(LocationCluster cluster) {
          if (cluster.isCluster) return 0;
          final id = cluster.single.id;
          if (id == selectedBranchId) return 3;
          if (id == nearestBranchId) return 2;
          return 1;
        }

        return priority(a).compareTo(priority(b));
      });

    return MarkerLayer(
      markers: [
        for (final cluster in orderedClusters)
          if (cluster.isCluster)
            Marker(
              key: Key(
                'location_cluster_${cluster.branches.map((b) => b.id).join('_')}',
              ),
              point: LatLng(cluster.latitude, cluster.longitude),
              width: 48,
              height: 48,
              child: _ClusterMarker(
                count: cluster.count,
                onTap: () => onClusterTap(cluster),
              ),
            )
          else
            _buildBranchMarker(
              branch: cluster.single,
              showAllLabels: showAllLabels,
              multipleInRestaurant:
                  (branchesPerRestaurant[cluster.single.restauranteId] ?? 1) >
                  1,
            ),
      ],
    );
  }

  Marker _buildBranchMarker({
    required Branch branch,
    required bool showAllLabels,
    required bool multipleInRestaurant,
  }) {
    final isNearest = branch.id == nearestBranchId;
    final isSelected = branch.id == selectedBranchId;
    final isOpen = branchScheduleStatus(branch, now: now).isOpen;
    final showLabel = showAllLabels || isSelected || isNearest;
    final label = branchMapLabel(
      branch,
      multipleBranchesInRestaurant: multipleInRestaurant,
    );

    return Marker(
      key: Key('location_marker_${branch.id}'),
      point: LatLng(branch.latitud!, branch.longitud!),
      width: 172,
      height: 88,
      alignment: Alignment.center,
      child: _BranchPinWithLabel(
        branch: branch,
        label: label,
        isOpen: isOpen,
        isNearest: isNearest,
        isSelected: isSelected,
        showLabel: showLabel,
        onTap: () => onMarkerTap(branch),
      ),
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

class _ClusterMarker extends StatelessWidget {
  const _ClusterMarker({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: GestureDetector(
        key: const Key('location_cluster_circle'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.accent,
              shape: BoxShape.circle,
              border: Border.all(color: colors.bgSecondary, width: 3),
              boxShadow: [
                BoxShadow(
                  color: colors.textPrimary.withValues(alpha: 0.28),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              '$count',
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.onAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BranchPinWithLabel extends StatelessWidget {
  const _BranchPinWithLabel({
    required this.branch,
    required this.label,
    required this.isOpen,
    required this.isNearest,
    required this.isSelected,
    required this.showLabel,
    required this.onTap,
  });

  final Branch branch;
  final String label;
  final bool isOpen;
  final bool isNearest;
  final bool isSelected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Color fill;
    final Color foreground;
    if (!isOpen) {
      // Cerrado: tono apagado con contraste ≥ 5,4:1 en claro y oscuro.
      fill = colors.textMuted;
      foreground = colors.bgSecondary;
    } else if (isNearest) {
      fill = colors.highlight;
      foreground = colors.onHighlight;
    } else {
      fill = colors.accent;
      foreground = colors.onAccent;
    }

    final circleSize = isSelected ? 40.0 : 32.0;
    final initial = restaurantInitial(branch);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            key: Key('location_pin_${branch.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 50,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.bgSecondary,
                        width: isSelected ? 3.5 : 2,
                      ),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: colors.accent.withValues(alpha: 0.45),
                            blurRadius: 0,
                            spreadRadius: 2.5,
                          ),
                        BoxShadow(
                          color: colors.textPrimary.withValues(alpha: 0.28),
                          blurRadius: isSelected ? 8 : 3,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: foreground,
                        fontSize: isSelected ? 17 : 14,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                  if (isNearest)
                    Positioned(
                      top: isSelected ? 0 : 4,
                      right: isSelected ? 2 : 5,
                      child: Container(
                        key: Key('location_nearest_badge_${branch.id}'),
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: colors.bgSecondary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isOpen
                                ? colors.highlightText
                                : colors.borderStrong,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.star,
                          size: 11,
                          color: isOpen
                              ? colors.highlightText
                              : colors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (showLabel)
            ExcludeSemantics(
              child: GestureDetector(
                key: Key('location_label_${branch.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.bgSecondary.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: isSelected ? colors.accent : colors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.textPrimary.withValues(alpha: 0.16),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      height: 1.15,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
