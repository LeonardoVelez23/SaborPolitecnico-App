import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';

class BranchPauseState extends Equatable {
  const BranchPauseState({
    this.pause = BranchPause.none,
    this.busy = false,
    this.actionFailure,
    this.now,
  });

  final BranchPause pause;

  /// Pausando o reanudando.
  final bool busy;
  final Failure? actionFailure;

  /// Momento de la última lectura: con él se sabe si la pausa sigue vigente.
  final DateTime? now;

  /// Hay una pausa vigente.
  bool get isPaused => pause.isActiveAt(now ?? DateTime.now());

  BranchPauseState copyWith({
    BranchPause? pause,
    bool? busy,
    Failure? Function()? actionFailure,
    DateTime? now,
  }) => BranchPauseState(
    pause: pause ?? this.pause,
    busy: busy ?? this.busy,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    now: now ?? this.now,
  );

  @override
  List<Object?> get props => [pause, busy, actionFailure, now];
}
