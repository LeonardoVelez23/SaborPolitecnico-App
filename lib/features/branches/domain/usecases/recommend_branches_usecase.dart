import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';
import 'package:sabor_politecnico/features/branches/domain/repositories/branches_repository.dart';

/// Locales recomendados para lo que el cliente escribe en el buscador.
///
/// El servidor acepta de 2 a 60 caracteres: el texto se recorta y, si es más
/// corto, no se consulta (lista vacía).
class RecommendBranchesUseCase {
  const RecommendBranchesUseCase(this._repository);

  static const minLength = 2;
  static const maxLength = 60;

  final BranchesRepository _repository;

  /// [location] solo si la app ya la tiene en memoria; no se guarda.
  Future<Result<List<BranchRecommendation>>> call(
    String query, {
    GeoPoint? location,
  }) {
    var text = query.trim();
    if (text.length < minLength) return Future.value(const Success([]));
    if (text.length > maxLength) text = text.substring(0, maxLength).trim();
    return _repository.recommendBranches(text, location: location);
  }
}
