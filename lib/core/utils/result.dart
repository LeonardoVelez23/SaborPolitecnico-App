import 'package:sabor_politecnico/core/errors/failures.dart';

/// Resultado de un repositorio o use case: éxito con valor o `Failure`.
///
/// ```dart
/// switch (await getProducts()) {
///   case Success(:final value): ...
///   case Failed(:final failure): ...
/// }
/// ```
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);

  final Failure failure;
}
