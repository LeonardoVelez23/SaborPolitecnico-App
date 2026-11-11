import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';

class LoginViewModel extends Cubit<LoginState> {
  LoginViewModel(this._login, this._session) : super(const LoginState());

  final LoginUseCase _login;
  final SessionCubit _session;

  void togglePasswordVisibility() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  Future<void> submit({
    required String identifier,
    required String password,
  }) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: LoginStatus.loading, errorMessage: () => null));

    final result = await _login(identifier: identifier, password: password);

    switch (result) {
      case Success(:final value):
        // Al iniciar la sesión, el router redirige al menú.
        await _session.start(value.token);
        if (!isClosed) emit(state.copyWith(status: LoginStatus.success));
      case Failed(:final failure):
        if (!isClosed) {
          emit(
            state.copyWith(
              status: LoginStatus.failure,
              errorMessage: () => failure.message,
            ),
          );
        }
    }
  }
}
