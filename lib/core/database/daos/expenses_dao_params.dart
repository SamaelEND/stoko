import 'package:equatable/equatable.dart';

final class CreateExpenseCategoryDaoParams extends Equatable {
  const CreateExpenseCategoryDaoParams({
    required this.code,
    required this.name,
    this.description,
    this.isActive = true,
    required this.createdAt,
  });

  final String code;
  final String name;
  final String? description;
  final bool isActive;
  final DateTime createdAt;

  @override
  List<Object?> get props => [code, name, description, isActive, createdAt];
}

final class UpdateExpenseCategoryDaoParams extends Equatable {
  const UpdateExpenseCategoryDaoParams({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.isActive,
  });

  final String id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [id, code, name, description, isActive];
}

final class CreateExpenseDaoParams extends Equatable {
  const CreateExpenseDaoParams({
    required this.concept,
    required this.amountCents,
    required this.categoryId,
    required this.servicePointId,
    this.personId,
    this.registeredByPersonId,
    this.note,
    required this.createdAt,
  });

  final String concept;
  final int amountCents;
  final String categoryId;
  final String servicePointId;
  final String? personId;
  final String? registeredByPersonId;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    concept,
    amountCents,
    categoryId,
    servicePointId,
    personId,
    registeredByPersonId,
    note,
    createdAt,
  ];
}

final class UpdateExpenseDaoParams extends Equatable {
  const UpdateExpenseDaoParams({
    required this.id,
    required this.concept,
    required this.amountCents,
    required this.categoryId,
    this.personId,
    this.registeredByPersonId,
    this.note,
  });

  final String id;
  final String concept;
  final int amountCents;
  final String categoryId;
  final String? personId;
  final String? registeredByPersonId;
  final String? note;

  @override
  List<Object?> get props => [
    id,
    concept,
    amountCents,
    categoryId,
    personId,
    registeredByPersonId,
    note,
  ];
}

/// Filtro de consulta de gastos por punto, período (fecha efectiva),
/// categorías, personas, sesiones y texto libre.
final class ExpenseFilterDaoParams extends Equatable {
  const ExpenseFilterDaoParams({
    required this.servicePointId,
    this.categoryIds = const {},
    this.personIds = const {},
    this.sessionIds = const {},
    this.fromDate,
    this.toDate,
    this.searchText,
  });

  final String servicePointId;
  final Set<String> categoryIds;
  final Set<String> personIds;
  final Set<String> sessionIds;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? searchText;

  @override
  List<Object?> get props => [
    servicePointId,
    categoryIds,
    personIds,
    sessionIds,
    fromDate,
    toDate,
    searchText,
  ];
}

/// Fila de gasto con nombres mostrables de categoría, personas y sesión.
final class ExpenseDaoRow extends Equatable {
  const ExpenseDaoRow({
    required this.id,
    required this.concept,
    required this.amountCents,
    required this.categoryId,
    required this.categoryCode,
    required this.categoryName,
    required this.servicePointId,
    this.personId,
    this.personName,
    this.personAlias,
    this.registeredByPersonId,
    this.registeredByName,
    this.registeredByAlias,
    this.sessionId,
    this.sessionOpenedAt,
    this.sessionClosedAt,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String concept;
  final int amountCents;
  final String categoryId;
  final String categoryCode;
  final String categoryName;
  final String servicePointId;
  final String? personId;
  final String? personName;
  final String? personAlias;
  final String? registeredByPersonId;
  final String? registeredByName;
  final String? registeredByAlias;
  final String? sessionId;
  final DateTime? sessionOpenedAt;
  final DateTime? sessionClosedAt;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    concept,
    amountCents,
    categoryId,
    categoryCode,
    categoryName,
    servicePointId,
    personId,
    personName,
    personAlias,
    registeredByPersonId,
    registeredByName,
    registeredByAlias,
    sessionId,
    sessionOpenedAt,
    sessionClosedAt,
    note,
    createdAt,
  ];
}

/// Total de gasto agrupado por categoría de gasto.
final class ExpenseCategoryTotalDaoRow extends Equatable {
  const ExpenseCategoryTotalDaoRow({
    required this.categoryId,
    required this.totalAmountCents,
    required this.count,
  });

  final String categoryId;
  final int totalAmountCents;
  final int count;

  @override
  List<Object?> get props => [categoryId, totalAmountCents, count];
}
