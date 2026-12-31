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

  final int id;
  final int sessionId;
  final int? personId;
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
