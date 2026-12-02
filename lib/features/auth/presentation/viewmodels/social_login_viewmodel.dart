import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/social_auth_usecases.dart';

class SocialLoginState extends Equatable {
  const SocialLoginState({
    this.providers = const [],
    this.busy,
    this.error,
    this.next,
  });

  /// Botones que se muestran ("Continuar con Google").
  final List<SocialProvider> providers;

  /// Proveedor en curso (su botón muestra la carga).
  final SocialProvider? busy;
  final Failure? error;

  /// Paso siguiente que la vista abre una vez: completar el registro o
  /// vincular la cuenta.
  final SocialLoginOutcome? next;

  bool get isBusy => busy != null;

  SocialLoginState copyWith({
    SocialProvider? Function()? busy,
    Failure? Function()? error,
    SocialLoginOutcome? Function()? next,
  }) => SocialLoginState(
    providers: providers,
    busy: busy != null ? busy() : this.busy,
    error: error != null ? error() : this.error,
    next: next != null ? next() : this.next,
  );

  @override
  List<Object?> get props => [providers, busy, error, next];
}

/// "Continuar con Google" del login y del registro (RF-49).
class SocialLoginViewModel extends Cubit<SocialLoginState> {
  SocialLoginViewModel(this._login, this._session)
    : super(SocialLoginState(providers: _login.providers));

  final SocialLoginUseCase _login;
  final SessionController _session;

  Future<void> signIn(SocialProvider provider) async {
    if (state.isBusy) return;
    emit(state.copyWith(busy: () => provider, error: () => null));
    final result = await _login(provider);
    if (isClosed) return;
    switch (result) {
      case Success(value: SocialSignedIn(:final session)):
        // El router lleva al menú al iniciar la sesión.
        await _session.start(session.token, user: session.user.toSessionUser());
        if (!isClosed) emit(state.copyWith(busy: () => null));
      case Success(value: SocialLoginCancelled()):
        // Cerrar la ventana de Google no es un error.
        emit(state.copyWith(busy: () => null));
      case Success(:final value):
        emit(state.copyWith(busy: () => null, next: () => value));
      case Failed(:final failure):
        emit(state.copyWith(busy: () => null, error: () => failure));
    }
  }

  /// La vista ya abrió el paso siguiente.
  void consumeNext() => emit(state.copyWith(next: () => null));

  void clearError() {
    if (state.error != null) emit(state.copyWith(error: () => null));
  }
}
