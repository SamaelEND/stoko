import 'package:equatable/equatable.dart';

/// Sesión de trabajo (turno o jornada) perteneciente a un punto de servicio.
final class WorkSession extends Equatable {
  const WorkSession({
    required this.id,
    required this.servicePointId,
    this.description,
    required this.openedAt,
    this.closedAt,
  });

  final String id;
  final String servicePointId;
  final String? description;
  final DateTime openedAt;
  final DateTime? closedAt;

  bool get isOpen => closedAt == null;

  @override
  List<Object?> get props => [
    id,
    servicePointId,
    description,
    openedAt,
    closedAt,
  ];
}
