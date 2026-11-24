import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';

enum TablesStatus { loading, ready, failure }

class TablesState extends Equatable {
  const TablesState({
    this.status = TablesStatus.loading,
    this.tables = const [],
    this.failure,
  });

  final TablesStatus status;
  final List<DiningTable> tables;
  final Failure? failure;

  @override
  List<Object?> get props => [status, tables, failure];
}
