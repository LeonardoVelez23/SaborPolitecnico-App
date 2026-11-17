import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

enum BranchStatus { loading, ready, failure }

class BranchState extends Equatable {
  const BranchState({
    this.status = BranchStatus.loading,
    this.branches = const [],
    this.selected,
    this.error,
  });

  final BranchStatus status;
  final List<Branch> branches;

  /// Sucursal cuyo menú se muestra; `null` = falta elegir.
  final Branch? selected;
  final Failure? error;

  BranchState copyWith({
    BranchStatus? status,
    List<Branch>? branches,
    Branch? Function()? selected,
    Failure? Function()? error,
  }) => BranchState(
    status: status ?? this.status,
    branches: branches ?? this.branches,
    selected: selected != null ? selected() : this.selected,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [status, branches, selected, error];
}
