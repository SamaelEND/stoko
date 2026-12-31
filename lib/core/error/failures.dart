import 'package:equatable/equatable.dart';

/// Base inmutable para fallos esperados en dominio y datos.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Fallo por reglas de negocio o datos de entrada inválidos.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Fallo al leer o escribir en la base de datos local.
final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Fallo cuando el registro solicitado no existe.
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// Fallo inesperado fuera de los casos controlados.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
