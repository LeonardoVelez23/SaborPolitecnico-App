import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

enum ChangePasswordStatus {
  idle,
  sendingCode,

  /// Reenviando con el formulario ya a la vista: no se oculta (UX-02).
  resendingCode,
  codeSent,
  changing,
  done,
}

class ChangePasswordState extends Equatable {
  const ChangePasswordState({
    this.status = ChangePasswordStatus.idle,
    this.error,
  });

  final ChangePasswordStatus status;
  final Failure? error;

  bool get codeSent =>
      status == ChangePasswordStatus.codeSent ||
      status == ChangePasswordStatus.resendingCode ||
      status == ChangePasswordStatus.changing;
  bool get isBusy =>
      status == ChangePasswordStatus.sendingCode ||
      status == ChangePasswordStatus.resendingCode ||
      status == ChangePasswordStatus.changing;

  @override
  List<Object?> get props => [status, error];
}
