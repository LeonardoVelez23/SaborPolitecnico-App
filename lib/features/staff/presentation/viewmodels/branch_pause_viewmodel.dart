import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/branch_pause_usecases.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_state.dart';

/// Pausa de pedidos de la sucursal del personal (RF-100). Se lee al entrar,
/// al volver a primer plano y cada [refreshInterval], para que el aviso
/// desaparezca solo cuando la pausa termina.
class BranchPauseViewModel extends Cubit<BranchPauseState> {
  BranchPauseViewModel(
    this._get,
    this._pause,
    this._resume, {
    required this.sucursalId,
    this.refreshInterval = const Duration(seconds: 30),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const BranchPauseState());

  final GetBranchPauseUseCase _get;
  final PauseBranchUseCase _pause;
  final ResumeBranchUseCase _resume;
  final int sucursalId;

  /// Cero: sin lectura periódica (pruebas).
  final Duration refreshInterval;
  final DateTime Function() _now;

  Timer? _timer;
  bool _loading = false;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    final result = await _get(sucursalId);
    _loading = false;
    if (isClosed) return;
    // Sin conexión u otro error: se conserva lo último que se supo.
    if (result case Success(:final value)) {
      emit(state.copyWith(pause: value, now: _now()));
    }
  }

  void start() {
    unawaited(load());
    resume(reload: false);
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  void resume({bool reload = true}) {
    _timer?.cancel();
    if (refreshInterval > Duration.zero) {
      _timer = Timer.periodic(refreshInterval, (_) => load());
    }
    if (reload) unawaited(load());
  }

  /// Pausa los pedidos [minutes] minutos, con un [reason] opcional.
  Future<bool> pauseOrders(int minutes, {String? reason}) =>
      _change(() => _pause(sucursalId, minutes, reason: reason));

  /// Reanuda los pedidos antes de tiempo.
  Future<bool> resumeOrders() =>
      _change(() => _resume(sucursalId), afterSuccess: BranchPause.none);

  void clearActionFailure() {
    if (state.actionFailure != null) {
      emit(state.copyWith(actionFailure: () => null));
    }
  }

  Future<bool> _change(
    Future<Result<void>> Function() action, {
    BranchPause? afterSuccess,
  }) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true, actionFailure: () => null));
    final result = await action();
    if (isClosed) return false;
    switch (result) {
      case Success():
        emit(state.copyWith(busy: false, pause: afterSuccess));
        await load();
        return true;
      case Failed(:final failure):
        emit(state.copyWith(busy: false, actionFailure: () => failure));
        return false;
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
