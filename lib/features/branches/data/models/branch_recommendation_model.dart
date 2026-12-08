import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';

/// Elemento de `GET /sucursales/recomendadas`: los campos de una sucursal más
/// `puntaje`, `distancia_km` (puede ser `null`) y `coincidencias`.
abstract final class BranchRecommendationModel {
  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);

  static List<BranchRecommendation> listFromJson(Object? json) {
    if (json is! List) throw _invalid;
    return [for (final item in json) fromJson(item)];
  }

  static BranchRecommendation fromJson(Object? json) {
    if (json is! Map) throw _invalid;
    final distance = json['distancia_km'];
    final matches = json['coincidencias'];
    return BranchRecommendation(
      branch: BranchModel.fromJson(json),
      score: json['puntaje'] is num ? (json['puntaje'] as num).toDouble() : 0,
      distanceKm: distance is num && distance.isFinite && distance >= 0
          ? distance.toDouble()
          : null,
      matches: matches is List
          ? [
              for (final m in matches)
                if (m is String && m.trim().isNotEmpty) m.trim(),
            ]
          : const [],
    );
  }
}
