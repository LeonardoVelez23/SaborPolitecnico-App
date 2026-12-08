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
import 'package:sabor_politecnico/features/branches/domain/usecases/google_review_links.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/locations_filter.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_floating_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/locations_filters_bar.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/locations_map.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/locations_sheet.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/map_camera_animator.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/open_directions.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/recommendations_section.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Pantalla inicial del cliente: mapa OpenStreetMap a pantalla completa con
/// panel deslizable ([LocationsSheet]) en vertical y vista lado a lado en
/// horizontal o tableta ancha.
///
/// Espera [BranchViewModel] y [LocationsViewModel] en el árbol vía `BlocProvider`.
class LocationsView extends StatefulWidget {
  const LocationsView({
    required this.onChoose,
    this.favoriteBranchIds = const <int>{},
    this.favoriteAction,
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

  /// IDs de sucursales marcadas como favoritas en el teléfono.
  final Set<int> favoriteBranchIds;

  /// Botón de favorito por local. [floating] es `true` en la tarjeta flotante
  /// sobre el mapa y `false` en la lista.
  final Widget Function(Branch branch, {bool floating})? favoriteAction;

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

class _LocationsViewState extends State<LocationsView>
    with TickerProviderStateMixin {
  late final MapController _mapController;
  late final bool _ownsMapController;
  late final MapCameraAnimator _cameraAnimator;
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final TextEditingController _searchController = TextEditingController();
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _ownsMapController = widget.mapController == null;
    _mapController = widget.mapController ?? MapController();
    _cameraAnimator = MapCameraAnimator(
      controller: _mapController,
      vsync: this,
      isMounted: () => mounted,
    );
  }

  @override
  void dispose() {
    _cameraAnimator.dispose();
    if (_ownsMapController) _mapController.dispose();
    _sheetController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _selectAndFocus(Branch branch, {LocationsSheetSnaps? collapseSnaps}) {
    context.read<LocationsViewModel>().selectBranch(branch.id);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (branch.location case final point?) {
      _cameraAnimator.moveTo(
        LatLng(point.latitude, point.longitude),
        disableAnimations: disableAnimations,
      );
    }
    if (collapseSnaps != null) {
      animateLocationsSheet(
        _sheetController,
        collapseSnaps.collapsed,
        disableAnimations: disableAnimations,
      );
    }
  }

  Future<void> _onMyLocation(BranchViewModel viewModel) async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final point = await viewModel.locateUser();
      if (!mounted) return;
      if (point != null) {
        _cameraAnimator.moveTo(
          LatLng(point.latitude, point.longitude),
          targetZoom: math.max(
            _mapController.camera.zoom,
            MapConstants.defaultZoom,
          ),
          disableAnimations: MediaQuery.disableAnimationsOf(context),
        );
      } else {
        ScaffoldMessenger.of(context).showAppSnackBar(
          content: Text(context.l10n.locationsLocationUnavailable),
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
    _cameraAnimator.fitCoordinates(
      points,
      padding: EdgeInsets.fromLTRB(48, 48, 48, bottomPadding),
      disableAnimations: MediaQuery.disableAnimationsOf(context),
    );
  }

  Future<void> _onDirections(Branch branch) async {
    final opened = await openBranchDirections(
      branch,
      launch: widget.launchUri,
      platform: widget.platform,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showAppSnackBar(content: Text(context.l10n.locationsOpenMapError));
    }
  }

  /// Botón «Ver reseñas en Google» solo si la sucursal tiene identificador.
  VoidCallback? _reviewsCallback(Branch branch) =>
      googleReviewsViewUri(branch) == null ? null : () => _onReviews(branch);

  Future<void> _onReviews(Branch branch) async {
    final url = googleReviewsViewUri(branch);
    if (url == null) return;
    final opened = await widget.launchUri(url);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showAppSnackBar(content: Text(context.l10n.reviewOpenError));
    }
  }

  void _clearFilters() {
    _searchController.clear();
    context.read<LocationsViewModel>().clearFilters();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.locationsTitle)),
    body: BlocConsumer<BranchViewModel, BranchState>(
      listenWhen: (previous, current) =>
          current.status == BranchStatus.ready &&
          current.error != null &&
          previous.error != current.error,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showAppSnackBar(content: Text(context.l10n.failure(state.error!))),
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
  );

  Widget _buildContent(
    BuildContext context,
    BranchState state,
    LocationsState locState,
    BranchViewModel viewModel,
  ) {
    final locationsVm = context.read<LocationsViewModel>();
    final restaurants = distinctRestaurants(state.branches);
    final filtered = filterAndSortLocations(
      state.branches,
      distances: state.distances,
      onlyOpen: locState.onlyOpen,
      onlyFavorites: locState.onlyFavorites,
      favoriteIds: widget.favoriteBranchIds,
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
        : filtered.where((b) => b.id == locState.selectedBranchId).firstOrNull;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 700 &&
            (constraints.maxHeight < 520 || constraints.maxWidth >= 900);

        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final tallSheet = textScale >= 1.5 || constraints.maxHeight < 520;
        final snaps = tallSheet
            ? const LocationsSheetSnaps(
                collapsed: 0.22,
                medium: 0.62,
                expanded: 0.92,
              )
            : const LocationsSheetSnaps(
                collapsed: 0.16,
                medium: 0.48,
                expanded: 0.90,
              );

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
            onClusterTap: (cluster) => _cameraAnimator.focusCluster(
              cluster,
              disableAnimations: MediaQuery.disableAnimationsOf(context),
            ),
            onMapTap: locationsVm.clearSelection,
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
                            onReviews: _reviewsCallback(branch),
                            favoriteButton: widget.favoriteAction?.call(
                              branch,
                              floating: true,
                            ),
                            onClose: locationsVm.clearSelection,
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
                      onRowTap: _selectAndFocus,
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
                      onReviews: _reviewsCallback(branch),
                      favoriteButton: widget.favoriteAction?.call(
                        branch,
                        floating: true,
                      ),
                      onClose: locationsVm.clearSelection,
                    ),
                  ),
                ),
              ),
            LocationsSheet(
              controller: _sheetController,
              snaps: snaps,
              count: filtered.length,
              onRefresh: viewModel.load,
              slivers: _buildListSlivers(
                context: context,
                state: state,
                locState: locState,
                restaurants: restaurants,
                filtered: filtered,
                nearestId: nearestId,
                selectedId: selectedBranch?.id,
                sideBySide: false,
                onRowTap: (branch) =>
                    _selectAndFocus(branch, collapseSnaps: snaps),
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
    final locationsVm = context.read<LocationsViewModel>();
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
          child: LocationsFiltersBar(
            searchController: _searchController,
            locState: locState,
            restaurants: restaurants,
            onSearchChanged: (query) =>
                locationsVm.setSearchQuery(query, location: state.userLocation),
            onClearSearch: () {
              _searchController.clear();
              locationsVm.setSearchQuery('');
            },
            onToggleFavorites: locationsVm.toggleOnlyFavorites,
            onToggleOpenNow: locationsVm.toggleOnlyOpen,
            onToggleRestaurant: locationsVm.toggleRestaurant,
          ),
        ),
      ),
      if (locState.searchQuery.trim().length >= 2 &&
          locState.recommendations.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: listPadding.copyWith(top: 0, bottom: 12),
            child: RecommendationsSection(
              query: locState.recommendationsQuery,
              recommendations: locState.recommendations,
              onChoose: (branch) => widget.onChoose(branch),
            ),
          ),
        ),
      if (filtered.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: listPadding,
            child: EmptyFilteredLocations(
              onClearFilters: _clearFilters,
              onlyFavoritesEmpty:
                  locState.onlyFavorites &&
                  !locState.onlyOpen &&
                  locState.restaurantId == null &&
                  locState.searchQuery.trim().isEmpty,
            ),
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
                onReviews: _reviewsCallback(branch),
                favoriteButton: widget.favoriteAction?.call(
                  branch,
                  floating: false,
                ),
              );
            },
          ),
        ),
    ];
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
