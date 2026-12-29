import 'package:flutter/foundation.dart';
import 'package:sabor_politecnico/core/platform/url_launcher.dart';

/// Abre un enlace externo; inyectable en pruebas.
typedef ExternalUriLauncher = Future<bool> Function(Uri url);

const UrlLauncher _defaultUrlLauncher = DeviceUrlLauncher();

Future<bool> defaultExternalLauncher(Uri url) =>
    _defaultUrlLauncher.openExternal(url);

/// URI de Google Maps web para indicaciones hacia un punto o dirección
/// (sin clave API).
Uri directionsFallbackUriFor({
  required String query,
  double? latitude,
  double? longitude,
}) {
  if (latitude != null && longitude != null) {
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$latitude,$longitude',
    });
  }
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': query,
  });
}

/// URI nativa `geo:` en Android para indicaciones hacia un punto o dirección.
Uri directionsAndroidGeoUriFor({
  required String label,
  required String query,
  double? latitude,
  double? longitude,
}) {
  if (latitude != null && longitude != null) {
    final coords = '$latitude,$longitude';
    final encodedLabel = Uri.encodeComponent(label);
    return Uri.parse('geo:$coords?q=$coords($encodedLabel)');
  }
  final encodedQuery = Uri.encodeComponent(query);
  return Uri.parse('geo:0,0?q=$encodedQuery');
}

/// Abre la aplicación de mapas del teléfono hacia una ubicación.
/// En Android intenta primero `geo:lat,lng?q=lat,lng(Nombre)` y, si falla,
/// abre la alternativa web de Google Maps. En iOS abre la alternativa web.
Future<bool> openDirections({
  required String label,
  required String query,
  double? latitude,
  double? longitude,
  ExternalUriLauncher launch = defaultExternalLauncher,
  TargetPlatform? platform,
}) async {
  final effectivePlatform = platform ?? defaultTargetPlatform;
  if (effectivePlatform == TargetPlatform.android) {
    final geoUri = directionsAndroidGeoUriFor(
      label: label,
      query: query,
      latitude: latitude,
      longitude: longitude,
    );
    if (await launch(geoUri)) return true;
  }
  return launch(
    directionsFallbackUriFor(
      query: query,
      latitude: latitude,
      longitude: longitude,
    ),
  );
}

/// Limpia un número telefónico para armar un enlace `tel:`; `null` si queda
/// vacío o sin dígitos.
String? sanitizePhoneNumber(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final hasPlus = trimmed.startsWith('+');
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return null;
  return hasPlus ? '+$digits' : digits;
}

/// Abre el marcador telefónico con `tel:`; devuelve `false` si el número no
/// es válido o no se pudo abrir.
Future<bool> openPhoneCall(
  String? phone, {
  ExternalUriLauncher launch = defaultExternalLauncher,
}) async {
  final cleaned = sanitizePhoneNumber(phone);
  if (cleaned == null) return false;
  return launch(Uri(scheme: 'tel', path: cleaned));
}
