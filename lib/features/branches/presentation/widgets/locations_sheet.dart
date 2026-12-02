import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';

enum LocationsSheetStage { collapsed, medium, expanded }

/// Alturas de ajuste del panel deslizable de «Locales».
class LocationsSheetSnaps {
  const LocationsSheetSnaps({
    required this.collapsed,
    required this.medium,
    required this.expanded,
  });

  final double collapsed;
  final double medium;
  final double expanded;

  List<double> get stops => [collapsed, medium, expanded];

  LocationsSheetStage stageFor(double extent) {
    if (extent < (collapsed + medium) / 2) return LocationsSheetStage.collapsed;
    if (extent < (medium + expanded) / 2) return LocationsSheetStage.medium;
    return LocationsSheetStage.expanded;
  }

  double nextExtent(double current) => switch (stageFor(current)) {
    LocationsSheetStage.collapsed => medium,
    LocationsSheetStage.medium => expanded,
    LocationsSheetStage.expanded => collapsed,
  };
}

/// Mueve el panel deslizable respetando la preferencia de reducir movimiento.
void animateLocationsSheet(
  DraggableScrollableController controller,
  double targetExtent, {
  required bool disableAnimations,
}) {
  if (!controller.isAttached) return;
  if (disableAnimations) {
    controller.jumpTo(targetExtent);
  } else {
    unawaited(
      controller.animateTo(
        targetExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}

/// Panel deslizable inferior sobre el mapa con asa accesible y lista de locales.
class LocationsSheet extends StatefulWidget {
  const LocationsSheet({
    required this.controller,
    required this.snaps,
    required this.count,
    required this.onRefresh,
    required this.slivers,
    super.key,
  });

  final DraggableScrollableController controller;
  final LocationsSheetSnaps snaps;
  final int count;
  final Future<void> Function() onRefresh;
  final List<Widget> slivers;

  @override
  State<LocationsSheet> createState() => _LocationsSheetState();
}

class _LocationsSheetState extends State<LocationsSheet> {
  double? _extent;
  LocationsSheetStage? _stage;

  void _cycleSheet() {
    final current = widget.controller.isAttached
        ? widget.controller.size
        : (_extent ?? widget.snaps.medium);
    animateLocationsSheet(
      widget.controller,
      widget.snaps.nextExtent(current),
      disableAnimations: MediaQuery.disableAnimationsOf(context),
    );
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<DraggableScrollableNotification>(
        onNotification: (notification) {
          _extent = notification.extent;
          final stage = widget.snaps.stageFor(notification.extent);
          if (stage != _stage) {
            setState(() => _stage = stage);
          }
          return false;
        },
        child: DraggableScrollableSheet(
          controller: widget.controller,
          initialChildSize: widget.snaps.medium,
          minChildSize: widget.snaps.collapsed,
          maxChildSize: widget.snaps.expanded,
          snap: true,
          snapSizes: widget.snaps.stops,
          builder: (context, scrollController) => Material(
            key: const Key('locations_sheet_surface'),
            color: context.colors.bgPrimary,
            elevation: 8,
            shadowColor: context.colors.textPrimary.withValues(alpha: 0.2),
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
              side: BorderSide(color: context.colors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: RefreshIndicator(
              onRefresh: widget.onRefresh,
              child: CustomScrollView(
                key: const Key('locations_list'),
                controller: scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _SheetDragHandle(
                      count: widget.count,
                      stage: _stage ?? LocationsSheetStage.medium,
                      onTap: _cycleSheet,
                    ),
                  ),
                  ...widget.slivers,
                ],
              ),
            ),
          ),
        ),
      );
}

class _SheetDragHandle extends StatelessWidget {
  const _SheetDragHandle({
    required this.count,
    required this.stage,
    required this.onTap,
  });

  final int count;
  final LocationsSheetStage stage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final semanticsLabel = switch (stage) {
      LocationsSheetStage.collapsed => l10n.locationsSheetHandleCollapsed,
      LocationsSheetStage.medium => l10n.locationsSheetHandleMedium,
      LocationsSheetStage.expanded => l10n.locationsSheetHandleExpanded,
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
