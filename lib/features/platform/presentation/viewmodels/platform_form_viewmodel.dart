import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';

/// Estado de un formulario que se envía al servidor: errores por campo
/// (validación local), error del servidor, envío en curso y el resultado.
class PlatformFormState<F extends Enum, T> extends Equatable {
  const PlatformFormState({
    this.errors = const {},
    this.busy = false,
    this.failure,
    this.saved,
  });

  final Map<F, MessageCode> errors;
  final bool busy;

  /// Error del servidor (duplicado, 400, 403...) o de red.
  final Failure? failure;

  /// Lo que devolvió el servidor al guardar; `null` mientras no se guarda.
  final T? saved;

  @override
  List<Object?> get props => [errors, busy, failure, saved];
}

/// Base de los formularios del superadmin: valida, bloquea el reenvío
/// mientras envía y deja el error del servidor visible junto al formulario.
abstract class PlatformFormViewModel<F extends Enum, T>
    extends Cubit<PlatformFormState<F, T>> {
  PlatformFormViewModel() : super(PlatformFormState<F, T>());

  /// Valida [checks] (campo → código de error o `null`); si todo está bien
  /// ejecuta [action]. `true` si se guardó.
  Future<bool> run(
    Map<F, MessageCode?> checks,
    Future<Result<T>> Function() action,
  ) async {
    if (state.busy) return false;
    final errors = <F, MessageCode>{
      for (final entry in checks.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
    if (errors.isNotEmpty) {
      emit(PlatformFormState<F, T>(errors: errors));
      return false;
    }
    emit(PlatformFormState<F, T>(busy: true));
    final result = await action();
    if (isClosed) return false;
    switch (result) {
      case Success(:final value):
        emit(PlatformFormState<F, T>(saved: value));
        return true;
      case Failed(:final failure):
        emit(PlatformFormState<F, T>(failure: failure));
        return false;
    }
  }

  /// Quita el error de [field] cuando la persona vuelve a escribir.
  void edited(F field) {
    if (!state.errors.containsKey(field) && state.failure == null) return;
    emit(
      PlatformFormState<F, T>(
        errors: {...state.errors}..remove(field),
        busy: state.busy,
        saved: state.saved,
      ),
    );
  }
}
