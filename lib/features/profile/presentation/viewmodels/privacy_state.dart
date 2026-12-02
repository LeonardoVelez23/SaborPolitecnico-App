import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';

enum PrivacyStatus { loading, ready, failure }

enum DeleteStatus { idle, deleting, failure, deleted }

class PrivacyState extends Equatable {
  const PrivacyState({
    this.status = PrivacyStatus.loading,
    this.data,
    this.error,
    this.deleteStatus = DeleteStatus.idle,
    this.deleteError,
  });

  final PrivacyStatus status;
  final MyData? data;
  final Failure? error;
  final DeleteStatus deleteStatus;
  final Failure? deleteError;

  bool get isDeleting => deleteStatus == DeleteStatus.deleting;

  PrivacyState copyWith({
    PrivacyStatus? status,
    MyData? Function()? data,
    Failure? Function()? error,
    DeleteStatus? deleteStatus,
    Failure? Function()? deleteError,
  }) => PrivacyState(
    status: status ?? this.status,
    data: data != null ? data() : this.data,
    error: error != null ? error() : this.error,
    deleteStatus: deleteStatus ?? this.deleteStatus,
    deleteError: deleteError != null ? deleteError() : this.deleteError,
  );

  @override
  List<Object?> get props => [status, data, error, deleteStatus, deleteError];
}
