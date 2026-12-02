import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/auth_session.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/get_legal_version_usecase.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/social_auth_usecases.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_state.dart';

/// Estado de completar el registro con Google (RF-50). Reutiliza los
/// estados del registro con contraseña.
class CompleteSocialRegistrationState extends Equatable {
  const CompleteSocialRegistrationState({
    this.status = RegisterStatus.initial,
    this.legalStatus = LegalVersionStatus.loading,
    this.legalVersion,
    this.acceptedTerms = false,
    this.error,
  });

  final RegisterStatus status;
  final LegalVersionStatus legalStatus;
  final String? legalVersion;
  final bool acceptedTerms;
  final Failure? error;

  bool get isSubmitting => status == RegisterStatus.submitting;

  CompleteSocialRegistrationState copyWith({
    RegisterStatus? status,
    LegalVersionStatus? legalStatus,
    String? Function()? legalVersion,
    bool? acceptedTerms,
    Failure? Function()? error,
  }) => CompleteSocialRegistrationState(
    status: status ?? this.status,
    legalStatus: legalStatus ?? this.legalStatus,
    legalVersion: legalVersion != null ? legalVersion() : this.legalVersion,
    acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    status,
    legalStatus,
    legalVersion,
    acceptedTerms,
    error,
  ];
}

/// Completar el registro tras entrar con Google por primera vez (RF-50).
/// Si se sale sin terminar, se cierra la sesión del proveedor.
class CompleteSocialRegistrationViewModel
    extends Cubit<CompleteSocialRegistrationState> {
  CompleteSocialRegistrationViewModel(
    this._complete,
    this._getLegalVersion,
    this._login,
    this._session,
  ) : super(const CompleteSocialRegistrationState());

  final CompleteSocialRegistrationUseCase _complete;
  final GetLegalVersionUseCase _getLegalVersion;
  final SocialLoginUseCase _login;
  final SessionController _session;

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

  void setAcceptedTerms({required bool accepted}) =>
      emit(state.copyWith(acceptedTerms: accepted));

  Future<void> submit({
    required String identificacion,
    required String nombres,
    required String apellidos,
    required String telefono,
  }) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(status: RegisterStatus.submitting, error: () => null));
    final result = await _complete(
      SocialRegistration(
        identificacion: identificacion,
        nombres: nombres,
        apellidos: apellidos,
        telefono: telefono,
        aceptaTerminos: state.acceptedTerms,
        versionLegal: state.legalVersion,
      ),
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        await _start(value);
      case Failed(:final failure):
        emit(
          state.copyWith(status: RegisterStatus.failure, error: () => failure),
        );
        // Los términos cambiaron mientras llenaba el formulario.
        if (failure.message.contains('se actualizaron')) {
          emit(state.copyWith(acceptedTerms: false));
          await loadLegalVersion();
        }
    }
  }

  Future<void> _start(AuthSession session) async {
    emit(state.copyWith(status: RegisterStatus.success));
    // El router lleva al menú al iniciar la sesión.
    await _session.start(session.token, user: session.user.toSessionUser());
  }

  @override
  Future<void> close() async {
    if (state.status != RegisterStatus.success) await _login.abandon();
    return super.close();
  }
}

enum LinkStatus { initial, submitting, success, failure }

class LinkSocialAccountState extends Equatable {
  const LinkSocialAccountState({this.status = LinkStatus.initial, this.error});

  final LinkStatus status;
  final Failure? error;

  bool get isSubmitting => status == LinkStatus.submitting;

  @override
  List<Object?> get props => [status, error];
}

/// Vincular Google a la cuenta existente con su contraseña (RF-51).
class LinkSocialAccountViewModel extends Cubit<LinkSocialAccountState> {
  LinkSocialAccountViewModel(this._link, this._login, this._session)
    : super(const LinkSocialAccountState());

  final LinkSocialAccountUseCase _link;
  final SocialLoginUseCase _login;
  final SessionController _session;

  void clearError() {
    if (state.error != null && !state.isSubmitting) {
      emit(const LinkSocialAccountState());
    }
  }

  Future<void> submit(String password) async {
    if (state.isSubmitting) return;
    emit(const LinkSocialAccountState(status: LinkStatus.submitting));
    final result = await _link(password);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(const LinkSocialAccountState(status: LinkStatus.success));
        await _session.start(value.token, user: value.user.toSessionUser());
      case Failed(:final failure):
        emit(
          LinkSocialAccountState(status: LinkStatus.failure, error: failure),
        );
    }
  }

  @override
  Future<void> close() async {
    if (state.status != LinkStatus.success) await _login.abandon();
    return super.close();
  }
}
