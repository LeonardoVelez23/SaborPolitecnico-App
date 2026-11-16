import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.error,
    this.obscurePassword = true,
    this.biometricEnabled = false,
  });

  final LoginStatus status;
  final Failure? error;
  final bool obscurePassword;

  /// Muestra "Ingresar con huella o rostro" (activado en este teléfono).
  final bool biometricEnabled;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    Failure? Function()? error,
    bool? obscurePassword,
    bool? biometricEnabled,
  }) => LoginState(
    status: status ?? this.status,
    error: error != null ? error() : this.error,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
  );

  @override
  List<Object?> get props => [status, error, obscurePassword, biometricEnabled];
}
