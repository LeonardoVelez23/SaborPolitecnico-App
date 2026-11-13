import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.error,
    this.obscurePassword = true,
  });

  final LoginStatus status;
  final Failure? error;
  final bool obscurePassword;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    Failure? Function()? error,
    bool? obscurePassword,
  }) => LoginState(
    status: status ?? this.status,
    error: error != null ? error() : this.error,
    obscurePassword: obscurePassword ?? this.obscurePassword,
  );

  @override
  List<Object?> get props => [status, error, obscurePassword];
}
