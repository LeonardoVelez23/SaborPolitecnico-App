import 'package:equatable/equatable.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.errorMessage,
    this.obscurePassword = true,
  });

  final LoginStatus status;
  final String? errorMessage;
  final bool obscurePassword;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    String? Function()? errorMessage,
    bool? obscurePassword,
  }) => LoginState(
    status: status ?? this.status,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    obscurePassword: obscurePassword ?? this.obscurePassword,
  );

  @override
  List<Object?> get props => [status, errorMessage, obscurePassword];
}
