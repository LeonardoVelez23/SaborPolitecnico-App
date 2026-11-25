import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.error,
    this.biometricEnabled = false,
    this.biometricFace = false,
  });

  final LoginStatus status;
  final Failure? error;

  /// Muestra "Ingresar con huella o rostro" (activado en este teléfono).
  final bool biometricEnabled;

  /// El teléfono usa el rostro: el botón muestra el ícono de rostro.
  final bool biometricFace;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    Failure? Function()? error,
    bool? biometricEnabled,
    bool? biometricFace,
  }) => LoginState(
    status: status ?? this.status,
    error: error != null ? error() : this.error,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    biometricFace: biometricFace ?? this.biometricFace,
  );

  @override
  List<Object?> get props => [status, error, biometricEnabled, biometricFace];
}
