import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';

/// Envía una ronda de la mesa (RF-56). Sin productos no se envía.
class PlaceTableOrderUseCase {
  const PlaceTableOrderUseCase(this._repository);

  final StaffRepository _repository;

  Future<Result<void>> call({
    required int tableId,
    required Map<int, int> items,
  }) async {
    final clean = {
      for (final e in items.entries)
        if (e.value > 0) e.key: e.value,
    };
    if (clean.isEmpty) return Failed(ValidationFailure(MessageCode.cartEmpty));
    return _repository.placeTableOrder(tableId: tableId, items: clean);
  }
}
