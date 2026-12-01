import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_card.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/locations_map.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/open_directions.dart';
import 'package:sabor_politecnico/shared/widgets/responsive.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

/// Pantalla inicial del cliente: mapa de OpenStreetMap con los locales y lista
/// debajo para elegir dónde pedir o abrir indicaciones.
class LocationsView extends StatefulWidget {
  const LocationsView({
    required this.onChoose,
    this.tileProvider,
    this.showMapTiles = true,
    this.launchUri = defaultExternalLauncher,
    this.platform,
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

  @override
  State<LocationsView> createState() => _LocationsViewState();
}

class _LocationsViewState extends State<LocationsView>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final Map<int, GlobalKey> _cardKeys = {};
  AnimationController? _cameraAnimation;
  int? _focusedBranchId;

  @override
  void dispose() {
    _cameraAnimation?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(int branchId) =>
      _cardKeys.putIfAbsent(branchId, GlobalKey.new);

  void _moveCameraTo(LatLng target) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final zoom = _mapController.camera.zoom < MapConstants.defaultZoom
        ? MapConstants.defaultZoom
        : _mapController.camera.zoom;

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

  void _onMarkerTap(Branch branch) {
    setState(() => _focusedBranchId = branch.id);
    final cardContext = _cardKeys[branch.id]?.currentContext;
    if (cardContext == null) return;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    unawaited(
      Scrollable.ensureVisible(
        cardContext,
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        alignment: 0.1,
      ),
    );
  }

  void _onRowTap(Branch branch) {
    setState(() => _focusedBranchId = branch.id);
    if (branch.location case final point?) {
      _moveCameraTo(LatLng(point.latitude, point.longitude));
    }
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.locationsTitle)),
    body: BlocConsumer<BranchViewModel, BranchState>(
      listenWhen: (previous, current) =>
          current.status == BranchStatus.ready &&
          current.error != null &&
          previous.error != current.error,
      listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failure(state.error!))),
      ),
      builder: (context, state) {
        final viewModel = context.read<BranchViewModel>();
        return switch (state.status) {
          BranchStatus.loading => const LoadingView(),
          BranchStatus.failure => MessageView.error(
            failure: state.error,
            onRetry: viewModel.load,
          ),
          BranchStatus.ready when state.branches.isEmpty => RefreshIndicator(
            onRefresh: viewModel.load,
            child: RefreshableMessageView(
              child: MessageView(
                icon: Icons.storefront_outlined,
                title: context.l10n.branchesEmptyTitle,
                message: context.l10n.branchesEmptyMessage,
              ),
            ),
          ),
          BranchStatus.ready => _buildContent(context, state, viewModel),
        };
      },
    ),
  );

  Widget _buildContent(
    BuildContext context,
    BranchState state,
    BranchViewModel viewModel,
  ) {
    final sorted = _sortBranches(state.branches, state.distances);
    final located = [
      for (final branch in sorted)
        if (branch.location != null) branch,
    ];
    final nearestId = state.nearest?.id;
    final focusedId = _focusedBranchId ?? nearestId ?? state.selected?.id;

    final mapWidget = Semantics(
      container: true,
      label: context.l10n.locationsMapSummary(located.length),
      excludeSemantics: true,
      child: LocationsMap(
        controller: _mapController,
        locatedBranches: located,
        userLocation: state.userLocation,
        nearestBranchId: nearestId,
        focusedBranchId: focusedId,
        onMarkerTap: _onMarkerTap,
        tileProvider: widget.tileProvider,
        showTiles: widget.showMapTiles,
        launchUri: widget.launchUri,
      ),
    );

    Widget buildList({required bool sideBySide}) {
      const basePadding = EdgeInsets.fromLTRB(16, 12, 16, 24);
      final padding = sideBySide ? basePadding : context.centered(basePadding);
      return RefreshIndicator(
        onRefresh: viewModel.load,
        child: SingleChildScrollView(
          key: const Key('locations_list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < sorted.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                KeyedSubtree(
                  key: _keyFor(sorted[i].id),
                  child: LocationCard(
                    branch: sorted[i],
                    focused: sorted[i].id == focusedId,
                    isNearest: sorted[i].id == nearestId,
                    distance: state.distances[sorted[i].id],
                    onTap: () => _onRowTap(sorted[i]),
                    onChoose: () => widget.onChoose(sorted[i]),
                    onDirections: () => _onDirections(sorted[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 700 &&
            (constraints.maxHeight < 520 || constraints.maxWidth >= 900);
        if (sideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: mapWidget),
              VerticalDivider(width: 1, color: context.colors.border),
              Expanded(flex: 6, child: buildList(sideBySide: true)),
            ],
          );
        }

        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final availableHeight = constraints.maxHeight;
        final fraction = textScale >= 1.5 || availableHeight < 520
            ? 0.30
            : 0.42;
        final mapHeight = (availableHeight * fraction).clamp(130.0, 320.0);

        return Column(
          children: [
            SizedBox(
              key: const Key('locations_map_box'),
              height: mapHeight,
              width: double.infinity,
              child: mapWidget,
            ),
            Divider(height: 1, color: context.colors.border),
            Expanded(child: buildList(sideBySide: false)),
          ],
        );
      },
    );
  }

  /// Ordena las sucursales por cercanía si hay distancias (las sin coordenadas
  /// van al final, conservando su orden original).
  static List<Branch> _sortBranches(
    List<Branch> branches,
    Map<int, double> distances,
  ) {
    if (distances.isEmpty) return branches;
    final order = {for (final (i, b) in branches.indexed) b.id: i};
    double distanceOf(Branch b) => distances[b.id] ?? double.infinity;
    return [...branches]..sort((a, b) {
      final cmp = distanceOf(a).compareTo(distanceOf(b));
      return cmp != 0 ? cmp : order[a.id]!.compareTo(order[b.id]!);
    });
  }
}
