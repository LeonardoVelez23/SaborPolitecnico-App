import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/branch_pause_repository.dart';

/// Lee la pausa de pedidos de la sucursal.
class GetBranchPauseUseCase {
  const GetBranchPauseUseCase(this._repository);

  final BranchPauseRepository _repository;

  Future<Result<BranchPause>> call(int sucursalId) =>
      _repository.get(sucursalId);
}

/// Pausa los pedidos en línea: 10, 20, 30 o 60 minutos y un motivo de hasta
/// 80 caracteres (RF-100).
class PauseBranchUseCase {
  const PauseBranchUseCase(this._repository);

  final BranchPauseRepository _repository;

  Future<Result<void>> call(int sucursalId, int minutes, {String? reason}) {
    final text = reason?.trim();
    if (!BranchPause.isValidMinutes(minutes) ||
        (text != null && text.length > BranchPause.maxReasonLength)) {
      return Future.value(Failed(ValidationFailure(MessageCode.fieldTooLong)));
    }
    return _repository.pause(
      sucursalId,
      minutes,
      reason: text == null || text.isEmpty ? null : text,
    );
  }
}

/// Reanuda los pedidos antes de que termine la pausa.
class ResumeBranchUseCase {
  const ResumeBranchUseCase(this._repository);

  final BranchPauseRepository _repository;

  Future<Result<void>> call(int sucursalId) => _repository.resume(sucursalId);
}
