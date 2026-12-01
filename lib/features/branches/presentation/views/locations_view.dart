import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/locations_filter.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/marker_clusterer.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_floating_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/locations_map.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/open_directions.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Pantalla inicial del cliente: mapa OpenStreetMap a pantalla completa con
/// panel deslizable (`DraggableScrollableSheet`) en vertical y vista lado a
/// lado en horizontal o tableta ancha.
class LocationsView extends StatefulWidget {
  const LocationsView({
    required this.onChoose,
    this.tileProvider,
    this.showMapTiles = true,
    this.launchUri = defaultExternalLauncher,
    this.platform,
    this.mapController,
    this.now,
    super.key,
  });

  /// Acción al tocar "Elegir" en un local (selecciona la sucursal y abre el
  /// menú, respetando la regla del carrito de otra sucursal).
  final Future<void> Function(Branch branch) onChoose;

  /// Proveedor de teselas del mapa; en pruebas se inyecta un doble sin red.
  final TileProvider? tileProvider;

  /// Permite desactivar la capa de teselas en pruebas.
  final bool showMapTiles;

  /// Lanzador de URLs externas (indicaciones y enlace de atribución).
  final ExternalUriLauncher launchUri;

  /// Plataforma objetivo; si es `null` se usa `defaultTargetPlatform`.
  final TargetPlatform? platform;

  /// Controlador de mapa opcional (útil para inspeccionar zoom/cámara en tests).
  final MapController? mapController;

  /// Reloj opcional para evaluar horarios de forma determinista en tests.
  final DateTime? now;

  @override
  State<LocationsView> createState() => _LocationsViewState();
}

enum _SheetStage { collapsed, medium, expanded }

class _SheetSnaps {
  const _SheetSnaps({
    required this.collapsed,
    required this.medium,
    required this.expanded,
  });

  final double collapsed;
  final double medium;
  final double expanded;

  List<double> get stops => [collapsed, medium, expanded];

  _SheetStage stageFor(double extent) {
    if (extent < (collapsed + medium) / 2) return _SheetStage.collapsed;
    if (extent < (medium + expanded) / 2) return _SheetStage.medium;
    return _SheetStage.expanded;
  }

  double nextExtent(double current) => switch (stageFor(current)) {
    _SheetStage.collapsed => medium,
    _SheetStage.medium => expanded,
    _SheetStage.expanded => collapsed,
  };
}

class _LocationsViewState extends State<LocationsView>
    with TickerProviderStateMixin {
  late final LocationsViewModel _locationsVm;
  late final MapController _mapController;
  late final bool _ownsMapController;
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final TextEditingController _searchController = TextEditingController();
  AnimationController? _cameraAnimation;
  double? _sheetExtent;
  _SheetStage? _sheetStage;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _locationsVm = LocationsViewModel();
    _ownsMapController = widget.mapController == null;
    _mapController = widget.mapController ?? MapController();
  }

  @override
  void dispose() {
    _cameraAnimation?.dispose();
    if (_ownsMapController) _mapController.dispose();
    _sheetController.dispose();
    _searchController.dispose();
    unawaited(_locationsVm.close());
    super.dispose();
  }

  void _moveCameraTo(LatLng target, {double? targetZoom}) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final currentZoom = _mapController.camera.zoom;
    final zoom =
        targetZoom ??
        (currentZoom < MapConstants.defaultZoom
            ? MapConstants.defaultZoom
            : currentZoom);

    _cameraAnimation?.stop();
    _cameraAnimation?.dispose();
    _cameraAnimation = null;

    if (disableAnimations) {
      _mapController.move(target, zoom);
      return;
    }

    final startCenter = _mapController.camera.center;
    final startZoom = _mapController.camera.zoom;
    final latTween = Tween<double>(
      begin: startCenter.latitude,
      end: target.latitude,
    );
    final lngTween = Tween<double>(
      begin: startCenter.longitude,
      end: target.longitude,
    );
    final zoomTween = Tween<double>(begin: startZoom, end: zoom);

    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _cameraAnimation = controller;
    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    );
    controller.addListener(() {
      if (!mounted) return;
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (identical(_cameraAnimation, controller)) {
          _cameraAnimation = null;
        }
        controller.dispose();
      }
    });
    unawaited(controller.forward());
  }

  void _fitCoordinates(
    List<LatLng> points, {
    EdgeInsets padding = const EdgeInsets.all(48),
  }) {
    if (points.isEmpty) return;
    if (points.length == 1) {
      _moveCameraTo(points.single, targetZoom: MapConstants.defaultZoom);
      return;
    }
    final fitted = CameraFit.coordinates(
      coordinates: points,
      padding: padding,
      maxZoom: MapConstants.fitMaxZoom,
    ).fit(_mapController.camera);
    _moveCameraTo(fitted.center, targetZoom: fitted.zoom);
  }

  void _animateSheetTo(double targetExtent) {
    if (!_sheetController.isAttached) return;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _sheetController.jumpTo(targetExtent);
    } else {
      unawaited(
        _sheetController.animateTo(
          targetExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _cycleSheet(_SheetSnaps snaps) {
    final current = _sheetController.isAttached
        ? _sheetController.size
        : (_sheetExtent ?? snaps.medium);
    _animateSheetTo(snaps.nextExtent(current));
  }

  void _selectAndFocus(Branch branch, {_SheetSnaps? collapseSnaps}) {
    _locationsVm.selectBranch(branch.id);
    if (branch.location case final point?) {
      _moveCameraTo(LatLng(point.latitude, point.longitude));
    }
    if (collapseSnaps != null) {
      _animateSheetTo(collapseSnaps.collapsed);
    }
  }

  void _onClusterTap(LocationCluster cluster) {
    final points = [
      for (final b in cluster.branches) LatLng(b.latitud!, b.longitud!),
    ];
    final currentZoom = _mapController.camera.zoom;
    final fitted = CameraFit.coordinates(
      coordinates: points,
      padding: const EdgeInsets.all(56),
      maxZoom: MapConstants.fitMaxZoom,
    ).fit(_mapController.camera);

    final targetZoom = fitted.zoom > currentZoom + 1.0
        ? fitted.zoom
        : math
              .max(MapConstants.clusterDisableZoom, currentZoom + 2.0)
              .clamp(MapConstants.minZoom, MapConstants.maxZoom);
    _moveCameraTo(fitted.center, targetZoom: targetZoom);
  }

  Future<void> _onMyLocation(BranchViewModel viewModel) async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final point = await viewModel.locateUser();
      if (!mounted) return;
      if (point != null) {
        _moveCameraTo(
          LatLng(point.latitude, point.longitude),
          targetZoom: math.max(_mapController.camera.zoom, MapConstants.defaultZoom),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.locationsLocationUnavailable)),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _onFitAll(List<Branch> located, {double bottomPadding = 48}) {
    final points = [
      for (final branch in located) LatLng(branch.latitud!, branch.longitud!),
    ];
    _fitCoordinates(
      points,
      padding: EdgeInsets.fromLTRB(48, 48, 48, bottomPadding),
    );
  }

  Future<void> _onDirections(Branch branch) async {
    final opened = await openBranchDirections(
      branch,
      launch: widget.launchUri,
      platform: widget.platform,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.locationsOpenMapError)),
      );
    }
  }

  void _clearFilters() {
    _searchController.clear();
    _locationsVm.clearFilters();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _locationsVm,
    child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.locationsTitle)),
      body: BlocConsumer<BranchViewModel, BranchState>(
        listenWhen: (previous, current) =>
            current.status == BranchStatus.ready &&
            current.error != null &&
            previous.error != current.error,
        listener: (context, state) => ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(content: Text(context.l10n.failure(state.error!))),
            ),
        builder: (context, branchState) {
          final viewModel = context.read<BranchViewModel>();
          return switch (branchState.status) {
            BranchStatus.loading => const LoadingView(),
            BranchStatus.failure => MessageView.error(
              failure: branchState.error,
              onRetry: viewModel.load,
            ),
            BranchStatus.ready when branchState.branches.isEmpty =>
              RefreshIndicator(
                onRefresh: viewModel.load,
                child: RefreshableMessageView(
                  child: MessageView(
                    icon: Icons.storefront_outlined,
                    title: context.l10n.branchesEmptyTitle,
                    message: context.l10n.branchesEmptyMessage,
                  ),
                ),
              ),
            BranchStatus.ready => BlocBuilder<LocationsViewModel, LocationsState>(
              builder: (context, locState) =>
                  _buildContent(context, branchState, locState, viewModel),
            ),
          };
        },
      ),
    ),
  );

  Widget _buildContent(
    BuildContext context,
    BranchState state,
    LocationsState locState,
    BranchViewModel viewModel,
  ) {
    final restaurants = distinctRestaurants(state.branches);
    final filtered = filterAndSortLocations(
      state.branches,
      distances: state.distances,
      onlyOpen: locState.onlyOpen,
      restaurantId: locState.restaurantId,
      searchQuery: locState.searchQuery,
      now: widget.now,
    );
    final located = [
      for (final branch in filtered)
        if (branch.location != null) branch,
    ];
    final nearestId = state.nearest?.id;
    final selectedBranch = locState.selectedBranchId == null
        ? null
        : filtered
              .where((b) => b.id == locState.selectedBranchId)
              .firstOrNull;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 700 &&
            (constraints.maxHeight < 520 || constraints.maxWidth >= 900);

        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final tallSheet = textScale >= 1.5 || constraints.maxHeight < 520;
        final snaps = tallSheet
            ? const _SheetSnaps(collapsed: 0.22, medium: 0.62, expanded: 0.92)
            : const _SheetSnaps(collapsed: 0.16, medium: 0.48, expanded: 0.90);

        final mapCanvas = Semantics(
          container: true,
          label: context.l10n.locationsMapSummary(located.length),
          excludeSemantics: true,
          child: LocationsMap(
            controller: _mapController,
            locatedBranches: located,
            userLocation: state.userLocation,
            nearestBranchId: nearestId,
            selectedBranchId: selectedBranch?.id,
            onMarkerTap: (branch) => _selectAndFocus(
              branch,
              collapseSnaps: sideBySide ? null : snaps,
            ),
            onClusterTap: _onClusterTap,
            onMapTap: _locationsVm.clearSelection,
            tileProvider: widget.tileProvider,
            showTiles: widget.showMapTiles,
            launchUri: widget.launchUri,
            attributionAlignment: sideBySide
                ? Alignment.bottomRight
                : Alignment.topLeft,
            now: widget.now,
          ),
        );

        final mapControls = Positioned(
          top: 12,
          right: 12,
          child: _MapActionButtons(
            locating: _locating,
            canFitAll: located.isNotEmpty,
            onMyLocation: () => _onMyLocation(viewModel),
            onFitAll: () => _onFitAll(
              located,
              bottomPadding: sideBySide
                  ? 48
                  : math.max(48, constraints.maxHeight * snaps.collapsed + 32),
            ),
          ),
        );

        if (sideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Positioned.fill(child: mapCanvas),
                    mapControls,
                    if (selectedBranch case final branch?)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: (constraints.maxHeight - 24).clamp(
                              100.0,
                              320.0,
                            ),
                          ),
                          child: LocationFloatingCard(
                            branch: branch,
                            isNearest: branch.id == nearestId,
                            distance: state.distances[branch.id],
                            now: widget.now,
                            onChoose: () => widget.onChoose(branch),
                            onDirections: () => _onDirections(branch),
                            onClose: _locationsVm.clearSelection,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              VerticalDivider(width: 1, color: context.colors.border),
              Expanded(
                flex: 6,
                child: RefreshIndicator(
                  onRefresh: viewModel.load,
                  child: CustomScrollView(
                    key: const Key('locations_list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: _buildListSlivers(
                      context: context,
                      state: state,
                      locState: locState,
                      restaurants: restaurants,
                      filtered: filtered,
                      nearestId: nearestId,
                      selectedId: selectedBranch?.id,
                      sideBySide: true,
                      onRowTap: (branch) => _selectAndFocus(branch),
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        final collapsedPx = constraints.maxHeight * snaps.collapsed;
        final floatingMaxHeight = (constraints.maxHeight - collapsedPx - 24)
            .clamp(120.0, 340.0);

        return Stack(
          children: [
            Positioned.fill(child: mapCanvas),
            mapControls,
            if (selectedBranch case final branch?)
              Positioned(
                left: 12,
                right: 12,
                bottom: collapsedPx + 12,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: ContentWidth.form,
                      maxHeight: floatingMaxHeight,
                    ),
                    child: LocationFloatingCard(
                      branch: branch,
                      isNearest: branch.id == nearestId,
                      distance: state.distances[branch.id],
                      now: widget.now,
                      onChoose: () => widget.onChoose(branch),
                      onDirections: () => _onDirections(branch),
                      onClose: _locationsVm.clearSelection,
                    ),
                  ),
                ),
              ),
            NotificationListener<DraggableScrollableNotification>(
              onNotification: (notification) {
                _sheetExtent = notification.extent;
                final stage = snaps.stageFor(notification.extent);
                if (stage != _sheetStage) {
                  setState(() => _sheetStage = stage);
                }
                return false;
              },
              child: DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: snaps.medium,
                minChildSize: snaps.collapsed,
                maxChildSize: snaps.expanded,
                snap: true,
                snapSizes: snaps.stops,
                builder: (context, scrollController) => Material(
                  key: const Key('locations_sheet_surface'),
                  color: context.colors.bgPrimary,
                  elevation: 8,
                  shadowColor: context.colors.textPrimary.withValues(
                    alpha: 0.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.lg),
                    ),
                    side: BorderSide(color: context.colors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: RefreshIndicator(
                    onRefresh: viewModel.load,
                    child: CustomScrollView(
                      key: const Key('locations_list'),
                      controller: scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _SheetDragHandle(
                            count: filtered.length,
                            stage: _sheetStage ?? _SheetStage.medium,
                            onTap: () => _cycleSheet(snaps),
                          ),
                        ),
                        ..._buildListSlivers(
                          context: context,
                          state: state,
                          locState: locState,
                          restaurants: restaurants,
                          filtered: filtered,
                          nearestId: nearestId,
                          selectedId: selectedBranch?.id,
                          sideBySide: false,
                          onRowTap: (branch) => _selectAndFocus(
                            branch,
                            collapseSnaps: snaps,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildListSlivers({
    required BuildContext context,
    required BranchState state,
    required LocationsState locState,
    required List<RestaurantOption> restaurants,
    required List<Branch> filtered,
    required int? nearestId,
    required int? selectedId,
    required bool sideBySide,
    required ValueChanged<Branch> onRowTap,
  }) {
    const baseFilterPadding = EdgeInsets.fromLTRB(16, 8, 16, 8);
    const baseListPadding = EdgeInsets.fromLTRB(16, 4, 16, 24);
    final filterPadding = sideBySide
        ? baseFilterPadding
        : context.centered(baseFilterPadding);
    final listPadding = sideBySide
        ? baseListPadding
        : context.centered(baseListPadding);

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: filterPadding,
          child: _LocationsFiltersBar(
            searchController: _searchController,
            locState: locState,
            restaurants: restaurants,
            onSearchChanged: _locationsVm.setSearchQuery,
            onClearSearch: () {
              _searchController.clear();
              _locationsVm.setSearchQuery('');
            },
            onToggleOpenNow: _locationsVm.toggleOnlyOpen,
            onToggleRestaurant: _locationsVm.toggleRestaurant,
          ),
        ),
      ),
      if (filtered.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: listPadding,
            child: _EmptyFilteredLocations(onClearFilters: _clearFilters),
          ),
        )
      else
        SliverPadding(
          padding: listPadding,
          sliver: SliverList.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final branch = filtered[index];
              return LocationCard(
                branch: branch,
                focused: branch.id == selectedId,
                isNearest: branch.id == nearestId,
                distance: state.distances[branch.id],
                now: widget.now,
                onTap: () => onRowTap(branch),
                onChoose: () => widget.onChoose(branch),
                onDirections: () => _onDirections(branch),
              );
            },
          ),
        ),
    ];
  }
}

class _SheetDragHandle extends StatelessWidget {
  const _SheetDragHandle({
    required this.count,
    required this.stage,
    required this.onTap,
  });

  final int count;
  final _SheetStage stage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final semanticsLabel = switch (stage) {
      _SheetStage.collapsed => l10n.locationsSheetHandleCollapsed,
      _SheetStage.medium => l10n.locationsSheetHandleMedium,
      _SheetStage.expanded => l10n.locationsSheetHandleExpanded,
    };

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: InkWell(
        key: const Key('locations_sheet_handle'),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.borderStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.locationsSheetCount(count),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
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

class _LocationsFiltersBar extends StatelessWidget {
  const _LocationsFiltersBar({
    required this.searchController,
    required this.locState,
    required this.restaurants,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onToggleOpenNow,
    required this.onToggleRestaurant,
  });

  final TextEditingController searchController;
  final LocationsState locState;
  final List<RestaurantOption> restaurants;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onToggleOpenNow;
  final ValueChanged<int> onToggleRestaurant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('locations_search_field'),
          controller: searchController,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.locationsSearchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: locState.searchQuery.isEmpty
                ? null
                : IconButton(
                    key: const Key('locations_search_clear'),
                    onPressed: onClearSearch,
                    tooltip: l10n.locationsSearchClear,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilterChip(
              key: const Key('locations_filter_open'),
              label: Text(l10n.locationsFilterOpenNow),
              selected: locState.onlyOpen,
              onSelected: (_) => onToggleOpenNow(),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              selectedColor: colors.accentMuted,
              checkmarkColor: colors.accent,
            ),
            if (restaurants.length > 1)
              for (final restaurant in restaurants)
                FilterChip(
                  key: Key('locations_filter_restaurant_${restaurant.id}'),
                  label: Text(restaurant.name),
                  selected: locState.restaurantId == restaurant.id,
                  onSelected: (_) => onToggleRestaurant(restaurant.id),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  selectedColor: colors.accentMuted,
                  checkmarkColor: colors.accent,
                ),
          ],
        ),
      ],
    );
  }
}

class _EmptyFilteredLocations extends StatelessWidget {
  const _EmptyFilteredLocations({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Padding(
      key: const Key('locations_filter_empty'),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 40, color: colors.textMuted),
          const SizedBox(height: 12),
          Text(
            l10n.locationsFilterEmptyTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.locationsFilterEmptyMessage,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('locations_clear_filters'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onClearFilters,
            child: Text(l10n.locationsClearFilters),
          ),
        ],
      ),
    );
  }
}

class _MapActionButtons extends StatelessWidget {
  const _MapActionButtons({
    required this.locating,
    required this.canFitAll,
    required this.onMyLocation,
    required this.onFitAll,
  });

  final bool locating;
  final bool canFitAll;
  final VoidCallback onMyLocation;
  final VoidCallback onFitAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: l10n.locationsMyLocation,
          child: FloatingActionButton.small(
            key: const Key('locations_my_location_fab'),
            heroTag: 'locations_my_location_fab',
            tooltip: l10n.locationsMyLocation,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: colors.bgSecondary,
            foregroundColor: colors.accent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: colors.borderStrong),
            ),
            onPressed: locating ? null : onMyLocation,
            child: locating
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.accent,
                    ),
                  )
                : const Icon(Icons.my_location),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: l10n.locationsFitAll,
          child: FloatingActionButton.small(
            key: const Key('locations_fit_all_fab'),
            heroTag: 'locations_fit_all_fab',
            tooltip: l10n.locationsFitAll,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: colors.bgSecondary,
            foregroundColor: canFitAll ? colors.accent : colors.disabledText,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: colors.borderStrong),
            ),
            onPressed: canFitAll ? onFitAll : null,
            child: const Icon(Icons.fit_screen_outlined),
          ),
        ),
      ],
    );
  }
}
