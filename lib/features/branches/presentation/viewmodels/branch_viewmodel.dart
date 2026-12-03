import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_usecases.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/nearest_branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';

/// Sucursal elegida (RF-37). Vive mientras hay sesión: el menú muestra la
/// de [BranchState.selected] y la lista permite cambiarla.
class BranchViewModel extends Cubit<BranchState> {
  BranchViewModel(this._load, this._save, [this._locate])
    : super(const BranchState());

  final LoadBranchesUseCase _load;
  final SaveBranchUseCase _save;
  final LocateBranchesUseCase? _locate;

  StreamSubscription<LocatedBranches>? _refining;

  /// Sucursal que la app eligió sola por cercanía y que el cliente no ha
  /// cambiado: la única que una lectura más precisa puede reemplazar.
  int? _autoSelectedId;

  /// Carga la lista. Al iniciar la sesión elige la más cercana si se sabe
  /// dónde está el teléfono; si no, la última usada (o la única). Después
  /// conserva la elegida, con sus datos al día.
  Future<void> load({bool silent = false}) async {
    final first = state.branches.isEmpty && state.selected == null;
    if (!silent && state.branches.isEmpty) {
      emit(state.copyWith(status: BranchStatus.loading, error: () => null));
    }
    final result = await _load();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        final current = state.selected;
        var selected = current == null
            ? value.selected
            : value.branches.where((b) => b.id == current.id).firstOrNull;
        var distances = state.distances;
        var userLocation = state.userLocation;
        Branch? nearest;
        final locate = _locate;
        if (first && locate != null) {
          final located = await locate(value.branches);
          if (isClosed) return;
          if (located != null) {
            userLocation = located.position;
            distances = located.distances;
            if (distances.length >= 2) {
              nearest = nearestBranch(value.branches, distances);
              if (nearest != null) {
                selected = nearest;
                _autoSelectedId = nearest.id;
                await _save(nearest);
                if (isClosed) return;
              }
            }
          }
        }
        if (first) _startRefining(value.branches);
        emit(
          BranchState(
            status: BranchStatus.ready,
            branches: value.branches,
            selected: selected,
            distances: distances,
            userLocation: userLocation,
            nearestAssigned: nearest ?? state.nearestAssigned,
          ),
        );
      case Failed(:final failure):
        if (!silent || state.branches.isEmpty) {
          emit(
            state.copyWith(
              status: state.branches.isEmpty ? BranchStatus.failure : null,
              error: () => failure,
            ),
          );
        }
    }
  }

  /// Elige [branch] y la recuerda para la próxima vez.
  Future<void> select(Branch branch) async {
    _autoSelectedId = null;
    emit(state.copyWith(selected: () => branch));
    await _save(branch);
  }

  /// Elige la sucursal [id] si está en la lista (p. ej. la del carrito
  /// guardado en el servidor). Devuelve si la encontró.
  Future<bool> selectById(int id) async {
    _autoSelectedId = null; // manda el carrito, no la cercanía
    if (state.selected?.id == id) return true;
    final branch = state.branches.where((b) => b.id == id).firstOrNull;
    if (branch == null) return false;
    await select(branch);
    return true;
  }

  /// Obtiene o actualiza la ubicación actual del cliente para el botón
  /// «Mi ubicación» del mapa. Devuelve `null` si no hay permiso o señal.
  Future<GeoPoint?> locateUser() async {
    final locate = _locate;
    if (locate == null) return state.userLocation;
    final located = await locate.locateNow(state.branches);
    if (isClosed) return null;
    if (located == null) return state.userLocation;
    _startRefining(state.branches);
    emit(
      state.copyWith(
        userLocation: () => located.position,
        distances: located.distances,
      ),
    );
    return located.position;
  }

  /// Afina la ubicación en segundo plano y recalcula las distancias con cada
  /// lectura mejor. No vuelve a anunciar «la más cercana» (`nearestAssigned`
  /// no cambia) y solo cambia la sucursal si la eligió la app y no el
  /// cliente ni el carrito.
  void _startRefining(List<Branch> branches) {
    final locate = _locate;
    if (locate == null || !branches.any((b) => b.location != null)) return;
    unawaited(_refining?.cancel());
    _refining = locate.refine(branches).listen((located) async {
      if (isClosed) return;
      emit(
        state.copyWith(
          userLocation: () => located.position,
          distances: located.distances,
        ),
      );
      final selected = state.selected;
      if (selected == null || selected.id != _autoSelectedId) return;
      if (located.distances.length < 2) return;
      final nearest = nearestBranch(state.branches, located.distances);
      if (nearest == null || nearest.id == selected.id) return;
      _autoSelectedId = nearest.id;
      emit(state.copyWith(selected: () => nearest));
      await _save(nearest);
    });
  }

  @override
  Future<void> close() {
    unawaited(_refining?.cancel());
    return super.close();
  }
}
