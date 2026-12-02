import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sabor_politecnico/core/constants/map_constants.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/marker_clusterer.dart';

/// Anima los desplazamientos y encuadres de cámara de un [MapController],
/// respetando la preferencia de reducir movimiento del sistema.
class MapCameraAnimator {
  MapCameraAnimator({
    required this._controller,
    required this._vsync,
    required this._isMounted,
  });

  final MapController _controller;
  final TickerProvider _vsync;
  final bool Function() _isMounted;
  AnimationController? _animation;

  void moveTo(
    LatLng target, {
    double? targetZoom,
    required bool disableAnimations,
  }) {
    final currentZoom = _controller.camera.zoom;
    final zoom =
        targetZoom ??
        (currentZoom < MapConstants.defaultZoom
            ? MapConstants.defaultZoom
            : currentZoom);

    _cancelAnimation();

    if (disableAnimations) {
      _controller.move(target, zoom);
      return;
    }

    final startCenter = _controller.camera.center;
    final startZoom = _controller.camera.zoom;
    final latTween = Tween<double>(
      begin: startCenter.latitude,
      end: target.latitude,
    );
    final lngTween = Tween<double>(
      begin: startCenter.longitude,
      end: target.longitude,
    );
    final zoomTween = Tween<double>(begin: startZoom, end: zoom);

    final animationController = AnimationController(
      vsync: _vsync,
      duration: const Duration(milliseconds: 300),
    );
    _animation = animationController;
    final curve = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOutCubic,
    );
    animationController.addListener(() {
      if (!_isMounted()) return;
      _controller.move(
        LatLng(latTween.evaluate(curve), lngTween.evaluate(curve)),
        zoomTween.evaluate(curve),
      );
    });
    animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (identical(_animation, animationController)) {
          _animation = null;
        }
        animationController.dispose();
      }
    });
    unawaited(animationController.forward());
  }

  void fitCoordinates(
    List<LatLng> points, {
    EdgeInsets padding = const EdgeInsets.all(48),
    required bool disableAnimations,
  }) {
    if (points.isEmpty) return;
    if (points.length == 1) {
      moveTo(
        points.single,
        targetZoom: MapConstants.defaultZoom,
        disableAnimations: disableAnimations,
      );
      return;
    }
    final fitted = CameraFit.coordinates(
      coordinates: points,
      padding: padding,
      maxZoom: MapConstants.fitMaxZoom,
    ).fit(_controller.camera);
    moveTo(
      fitted.center,
      targetZoom: fitted.zoom,
      disableAnimations: disableAnimations,
    );
  }

  void focusCluster(
    LocationCluster cluster, {
    required bool disableAnimations,
  }) {
    final points = [
      for (final b in cluster.branches) LatLng(b.latitud!, b.longitud!),
    ];
    final currentZoom = _controller.camera.zoom;
    final fitted = CameraFit.coordinates(
      coordinates: points,
      padding: const EdgeInsets.all(56),
      maxZoom: MapConstants.fitMaxZoom,
    ).fit(_controller.camera);

    final targetZoom = fitted.zoom > currentZoom + 1.0
        ? fitted.zoom
        : math
              .max(MapConstants.clusterDisableZoom, currentZoom + 2.0)
              .clamp(MapConstants.minZoom, MapConstants.maxZoom);
    moveTo(
      fitted.center,
      targetZoom: targetZoom,
      disableAnimations: disableAnimations,
    );
  }

  void _cancelAnimation() {
    _animation?.stop();
    _animation?.dispose();
    _animation = null;
  }

  void dispose() {
    _animation?.dispose();
    _animation = null;
  }
}
