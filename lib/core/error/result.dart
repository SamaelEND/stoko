import 'failures.dart';

/// Resultado inmutable para operaciones de dominio y datos sin excepciones no controladas.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is FailureResult<T>;
}

/// Operación completada con un valor de retorno.
final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

/// Operación fallida con un [Failure] tipado del dominio.
final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}
