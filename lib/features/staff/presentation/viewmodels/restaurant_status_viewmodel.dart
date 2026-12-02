import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_restaurant_status_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_state.dart';

/// Aviso de restaurante suspendido por la plataforma. Consulta al entrar, al
/// volver a primer plano y cada [refreshInterval] (no cada 10 s).
class RestaurantStatusViewModel extends Cubit<RestaurantStatusState> {
  RestaurantStatusViewModel(
    this._getStatus, {
    this.refreshInterval = const Duration(minutes: 5),
  }) : super(const RestaurantStatusState());

  final GetRestaurantStatusUseCase _getStatus;

  /// Cero: sin consulta periódica (pruebas).
  final Duration refreshInterval;

  Timer? _timer;
  bool _loading = false;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    final result = await _getStatus();
    _loading = false;
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(RestaurantStatusState(status: value));
      case Failed():
        // Sin conexión u otro error: se conserva lo último que se supo.
        break;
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

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
