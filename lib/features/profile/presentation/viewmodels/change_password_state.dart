import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

enum ChangePasswordStatus { idle, sendingCode, codeSent, changing, done }

class ChangePasswordState extends Equatable {
  const ChangePasswordState({
    this.status = ChangePasswordStatus.idle,
    this.error,
  });

  final ChangePasswordStatus status;
  final Failure? error;

  bool get codeSent =>
      status == ChangePasswordStatus.codeSent ||
      status == ChangePasswordStatus.changing;
  bool get isBusy =>
      status == ChangePasswordStatus.sendingCode ||
      status == ChangePasswordStatus.changing;

  @override
  List<Object?> get props => [status, error];
}
