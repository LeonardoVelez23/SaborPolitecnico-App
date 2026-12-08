import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

/// Sucursal recomendada para un texto de búsqueda
/// (`GET /sucursales/recomendadas`).
class BranchRecommendation extends Equatable {
  const BranchRecommendation({
    required this.branch,
    required this.score,
    this.distanceKm,
    this.matches = const [],
  });

  final Branch branch;

  /// Puntaje de relevancia que calcula el servidor.
  final double score;

  /// Distancia en km desde la ubicación enviada; `null` si no se envió.
  final double? distanceKm;

  /// Por qué coincide, en español: «Etiqueta: Mariscos», «Producto: Ceviche».
  final List<String> matches;

  @override
  List<Object?> get props => [branch, score, distanceKm, matches];
}
