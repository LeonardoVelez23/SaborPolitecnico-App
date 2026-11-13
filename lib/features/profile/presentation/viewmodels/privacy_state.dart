import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';

enum PrivacyStatus { loading, ready, failure }

enum DeleteStatus { idle, deleting, failure, deleted }

class PrivacyState extends Equatable {
  const PrivacyState({
    this.status = PrivacyStatus.loading,
    this.data,
    this.errorMessage,
    this.deleteStatus = DeleteStatus.idle,
    this.deleteError,
  });

  final PrivacyStatus status;
  final MyData? data;
  final String? errorMessage;
  final DeleteStatus deleteStatus;
  final String? deleteError;

  bool get isDeleting => deleteStatus == DeleteStatus.deleting;

  PrivacyState copyWith({
    PrivacyStatus? status,
    MyData? Function()? data,
    String? Function()? errorMessage,
    DeleteStatus? deleteStatus,
    String? Function()? deleteError,
  }) => PrivacyState(
    status: status ?? this.status,
    data: data != null ? data() : this.data,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    deleteStatus: deleteStatus ?? this.deleteStatus,
    deleteError: deleteError != null ? deleteError() : this.deleteError,
  );

  @override
  List<Object?> get props => [
    status,
    data,
    errorMessage,
    deleteStatus,
    deleteError,
  ];
}
