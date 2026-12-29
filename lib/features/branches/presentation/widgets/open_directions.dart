import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/core/platform/open_directions.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

export 'package:sabor_politecnico/core/platform/open_directions.dart'
    show ExternalUriLauncher, defaultExternalLauncher;

/// URI de Google Maps web para indicaciones hacia [branch] (sin clave API).
Uri directionsFallbackUri(Branch branch) {
  final point = branch.location;
  return directionsFallbackUriFor(
    latitude: point?.latitude,
    longitude: point?.longitude,
    query: '${branch.restauranteNombre} ${branch.nombre}, ${branch.direccion}',
  );
}

/// URI nativa `geo:` en Android para indicaciones hacia [branch].
Uri directionsAndroidGeoUri(Branch branch) {
  final label = '${branch.restauranteNombre} - ${branch.nombre}';
  final point = branch.location;
  return directionsAndroidGeoUriFor(
    latitude: point?.latitude,
    longitude: point?.longitude,
    label: label,
    query: '$label, ${branch.direccion}',
  );
}

/// Abre la aplicación de mapas del teléfono hacia [branch].
/// En Android intenta primero `geo:lat,lng?q=lat,lng(Nombre)` y, si falla,
/// abre la alternativa web de Google Maps. En iOS abre la alternativa web.
Future<bool> openBranchDirections(
  Branch branch, {
  ExternalUriLauncher launch = defaultExternalLauncher,
  TargetPlatform? platform,
}) {
  final label = '${branch.restauranteNombre} - ${branch.nombre}';
  final point = branch.location;
  return openDirections(
    latitude: point?.latitude,
    longitude: point?.longitude,
    label: label,
    query: '$label, ${branch.direccion}',
    launch: launch,
    platform: platform,
  );
}
