import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/get_tables_usecase.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_state.dart';

/// Mesas de la sucursal con su ocupación (RF-56, RN-39).
class TablesViewModel extends Cubit<TablesState> {
  TablesViewModel(
    this._getTables,
    this.sucursalId, {
    this.refreshInterval = const Duration(seconds: 10),
  }) : super(const TablesState());

  final GetTablesUseCase _getTables;
  final int sucursalId;

  /// Cero: sin recarga automática (pruebas).
  final Duration refreshInterval;

  Timer? _timer;
  bool _loading = false;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    final result = await _getTables(sucursalId);
    _loading = false;
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(TablesState(status: TablesStatus.ready, tables: value));
      case Failed(:final failure):
        if (state.status != TablesStatus.ready) {
          emit(TablesState(status: TablesStatus.failure, failure: failure));
        }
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
