import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';

/// Mesas de la sucursal (RN-39), en orden natural ("Mesa 2" antes que
/// "Mesa 10").
class GetTablesUseCase {
  const GetTablesUseCase(this._repository);

  final StaffRepository _repository;

  Future<Result<List<DiningTable>>> call(int sucursalId) async {
    final result = await _repository.getTables(sucursalId);
    if (result case Success(:final value)) {
      return Success(
        value.toList()..sort((a, b) => naturalCompare(a.nombre, b.nombre)),
      );
    }
    return result;
  }
}

/// Compara textos tratando los números como números.
int naturalCompare(String a, String b) {
  final pattern = RegExp(r'(\d+)|(\D+)');
  final pa = pattern.allMatches(a.toLowerCase()).map((m) => m[0]!).toList();
  final pb = pattern.allMatches(b.toLowerCase()).map((m) => m[0]!).toList();
  for (var i = 0; i < pa.length && i < pb.length; i++) {
    final na = int.tryParse(pa[i]);
    final nb = int.tryParse(pb[i]);
    final cmp = na != null && nb != null
        ? na.compareTo(nb)
        : pa[i].compareTo(pb[i]);
    if (cmp != 0) return cmp;
  }
  return pa.length.compareTo(pb.length);
}
