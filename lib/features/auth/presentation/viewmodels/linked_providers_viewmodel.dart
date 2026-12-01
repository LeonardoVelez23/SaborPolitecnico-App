import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/social_auth_usecases.dart';

class LinkedProvidersState extends Equatable {
  const LinkedProvidersState({
    this.linked,
    this.loading = false,
    this.unlinking,
    this.error,
  });

  /// `null` mientras no cargó o si el servidor no lo ofrece.
  final LinkedProviders? linked;
  final bool loading;
  final SocialProvider? unlinking;
  final Failure? error;

  @override
  List<Object?> get props => [linked, loading, unlinking, error];
}

/// Perfil → formas de entrar: Google vinculado y desvincular (RF-51).
class LinkedProvidersViewModel extends Cubit<LinkedProvidersState> {
  LinkedProvidersViewModel(this._useCase) : super(const LinkedProvidersState());

  final ManageLinkedProvidersUseCase _useCase;

  Future<void> load() async {
    emit(const LinkedProvidersState(loading: true));
    final result = await _useCase.load();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => LinkedProvidersState(linked: value),
      // Sin el dato no se muestra nada: no es una función esencial.
      Failed() => const LinkedProvidersState(),
    });
  }

  Future<void> unlink(SocialProvider provider) async {
    final current = state.linked;
    if (current == null || !current.canUnlink(provider)) return;
    emit(LinkedProvidersState(linked: current, unlinking: provider));
    final result = await _useCase.unlink(provider, current);
    if (isClosed) return;
    switch (result) {
      case Success(value: true):
        emit(
          LinkedProvidersState(
            linked: LinkedProviders(
              providers: {...current.providers}..remove(provider),
              hasPassword: current.hasPassword,
            ),
          ),
        );
      case Success():
        emit(LinkedProvidersState(linked: current));
      case Failed(:final failure):
        emit(LinkedProvidersState(linked: current, error: failure));
    }
  }
}
