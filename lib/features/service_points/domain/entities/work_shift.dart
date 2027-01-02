import 'package:equatable/equatable.dart';

/// Turno (relevo) dentro de una sesión de trabajo del día.
final class WorkShift extends Equatable {
  const WorkShift({
    required this.id,
    required this.sessionId,
    this.personId,
    this.label,
    required this.openedAt,
    this.closedAt,
  });

  final String id;
  final String sessionId;
  final String? personId;
  final String? label;
  final DateTime openedAt;
  final DateTime? closedAt;

  bool get isOpen => closedAt == null;

  @override
  List<Object?> get props => [
    id,
    sessionId,
    personId,
    label,
    openedAt,
    closedAt,
  ];
}
