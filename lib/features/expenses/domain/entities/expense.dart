import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';

/// Gasto operativo registrado en un punto de servicio.
final class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.concept,
    required this.amount,
    required this.categoryId,
    required this.categoryCode,
    required this.categoryName,
    required this.servicePointId,
    this.personId,
    this.personName,
    this.registeredByPersonId,
    this.registeredByName,
    this.sessionId,
    this.sessionOpenedAt,
    this.sessionClosedAt,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String concept;
  final Money amount;
  final String categoryId;
  final String categoryCode;
  final String categoryName;
  final String servicePointId;

  /// Persona a quien se atribuye el gasto (quien gastó), opcional.
  final String? personId;
  final String? personName;

  /// Persona que registró el gasto en el sistema, opcional.
  final String? registeredByPersonId;
  final String? registeredByName;

  /// Sesión de trabajo asociada automáticamente al registrar el gasto.
  final String? sessionId;
  final DateTime? sessionOpenedAt;
  final DateTime? sessionClosedAt;
  final String? note;
  final DateTime createdAt;

  /// Fecha efectiva de agrupación: la apertura de la sesión manda si existe.
  DateTime get effectiveDate => sessionOpenedAt ?? createdAt;

  bool get hasSession => sessionId != null;

  @override
  List<Object?> get props => [
    id,
    concept,
    amount,
    categoryId,
    categoryCode,
    categoryName,
    servicePointId,
    personId,
    personName,
    registeredByPersonId,
    registeredByName,
    sessionId,
    sessionOpenedAt,
    sessionClosedAt,
    note,
    createdAt,
  ];
}
