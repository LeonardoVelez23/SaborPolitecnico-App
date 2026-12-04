import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

/// Enlaces a las reseñas de Google de una sucursal (RF-88, RN-76).
///
/// SaborHub no guarda ni muestra reseñas: solo abre Google Maps. Sin
/// identificador (`null` o vacío) no hay enlace y no se muestra nada.

String? _cleanPlaceId(String? placeId) {
  final id = placeId?.trim();
  return id == null || id.isEmpty ? null : id;
}

/// Ficha del local en Google Maps, donde se ven las reseñas.
Uri? googleReviewsViewUri(Branch branch) {
  final id = _cleanPlaceId(branch.googlePlaceId);
  if (id == null) return null;
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '${branch.restauranteNombre} ${branch.nombre}',
    'query_place_id': id,
  });
}

/// Formulario de Google para escribir una reseña del local.
Uri? googleReviewWriteUri(String? placeId) {
  final id = _cleanPlaceId(placeId);
  if (id == null) return null;
  return Uri.https('search.google.com', '/local/writereview', {'placeid': id});
}
