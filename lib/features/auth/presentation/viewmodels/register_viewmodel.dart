import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/registration.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/tipo_cliente.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/get_legal_version_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/login_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/register_usecase.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';

/// Registro de cliente (RF-01). Tras crear la cuenta inicia sesión con los
/// mismos datos, así el usuario entra directo al menú.
class RegisterViewModel extends Cubit<RegisterState> {
  RegisterViewModel(
    this._register,
    this._getLegalVersion,
    this._login,
    this._session,
  ) : super(const RegisterState());

  final RegisterUseCase _register;
  final GetLegalVersionUseCase _getLegalVersion;
  final LoginUseCase _login;
  final SessionCubit _session;

  Future<void> loadLegalVersion() async {
    emit(state.copyWith(legalStatus: LegalVersionStatus.loading));
    final result = await _getLegalVersion();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            legalStatus: LegalVersionStatus.ready,
            legalVersion: () => value,
          ),
        );
      case Failed():
        emit(state.copyWith(legalStatus: LegalVersionStatus.failure));
    }
  }

  void selectTipoCliente(TipoCliente? tipo) =>
      emit(state.copyWith(tipoCliente: () => tipo));

  void setAcceptedTerms({required bool accepted}) =>
      emit(state.copyWith(acceptedTerms: accepted));

  Future<void> submit({
    required String identificacion,
    required String nombres,
    required String apellidos,
    required String correo,
    required String telefono,
    required String contrasenia,
  }) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(status: RegisterStatus.submitting, error: () => null));

    final registered = await _register(
      Registration(
        identificacion: identificacion,
        nombres: nombres,
        apellidos: apellidos,
        correo: correo,
        telefono: telefono,
        tipoCliente: state.tipoCliente,
        contrasenia: contrasenia,
        aceptaTerminos: state.acceptedTerms,
        versionLegal: state.legalVersion,
      ),
    );
    if (registered case Failed(:final failure)) {
      if (!isClosed) _fail(failure);
      // Si los términos cambiaron mientras llenaba el formulario, se recarga
      // la versión para que vuelva a aceptarlos.
      if (failure.message.contains('se actualizaron') && !isClosed) {
        emit(state.copyWith(acceptedTerms: false));
        await loadLegalVersion();
      }
      return;
    }

    final session = await _login(
      identifier: correo.trim().toLowerCase(),
      password: contrasenia,
    );
    if (isClosed) return;
    switch (session) {
      case Success(:final value):
        // Al iniciar la sesión, el router lleva al menú.
        await _session.start(value.token);
        if (!isClosed) emit(state.copyWith(status: RegisterStatus.success));
      case Failed():
        // La cuenta sí se creó: que inicie sesión a mano.
        _fail(AppFailure(MessageCode.accountCreatedLoginManually));
    }
  }

  void _fail(Failure failure) => emit(
    state.copyWith(status: RegisterStatus.failure, error: () => failure),
  );
}
