import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre un enlace externo; inyectable en pruebas.
typedef ExternalUriLauncher = Future<bool> Function(Uri url);

Future<bool> defaultExternalLauncher(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}

/// URI de Google Maps web para indicaciones hacia [branch] (sin clave API).
Uri directionsFallbackUri(Branch branch) {
  if (branch.location case final point?) {
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${point.latitude},${point.longitude}',
    });
  }
  final query =
      '${branch.restauranteNombre} ${branch.nombre}, ${branch.direccion}';
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': query,
  });
}

/// URI nativa `geo:` en Android para indicaciones hacia [branch].
Uri directionsAndroidGeoUri(Branch branch) {
  final label = '${branch.restauranteNombre} - ${branch.nombre}';
  if (branch.location case final point?) {
    final coords = '${point.latitude},${point.longitude}';
    final encodedLabel = Uri.encodeComponent(label);
    return Uri.parse('geo:$coords?q=$coords($encodedLabel)');
  }
  final query = Uri.encodeComponent('$label, ${branch.direccion}');
  return Uri.parse('geo:0,0?q=$query');
}

/// Abre la aplicación de mapas del teléfono hacia [branch].
/// En Android intenta primero `geo:lat,lng?q=lat,lng(Nombre)` y, si falla,
/// abre la alternativa web de Google Maps. En iOS abre la alternativa web.
Future<bool> openBranchDirections(
  Branch branch, {
  ExternalUriLauncher launch = defaultExternalLauncher,
  TargetPlatform? platform,
}) async {
  final effectivePlatform = platform ?? defaultTargetPlatform;
  if (effectivePlatform == TargetPlatform.android) {
    final geoUri = directionsAndroidGeoUri(branch);
    if (await launch(geoUri)) return true;
  }
  return launch(directionsFallbackUri(branch));
}
