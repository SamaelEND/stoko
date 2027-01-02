import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../entities/expense.dart';
import '../entities/expense_category.dart';
import '../entities/expense_summary.dart';

final class CreateExpenseParams extends Equatable {
  const CreateExpenseParams({
    required this.concept,
    required this.amount,
    required this.categoryId,
    required this.servicePointId,
    this.personId,
    this.registeredByPersonId,
    this.note,
    required this.createdAt,
  });

  final String concept;
  final Money amount;
  final String categoryId;
  final String servicePointId;
  final String? personId;
  final String? registeredByPersonId;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    concept,
    amount,
    categoryId,
    servicePointId,
    personId,
    registeredByPersonId,
    note,
    createdAt,
  ];
}

final class UpdateExpenseParams extends Equatable {
  const UpdateExpenseParams({
    required this.id,
    required this.concept,
    required this.amount,
    required this.categoryId,
    this.personId,
    this.registeredByPersonId,
    this.note,
  });

  final String id;
  final String concept;
  final Money amount;
  final String categoryId;
  final String? personId;
  final String? registeredByPersonId;
  final String? note;

  @override
  List<Object?> get props => [
    id,
    concept,
    amount,
    categoryId,
    personId,
    registeredByPersonId,
    note,
  ];
}

/// Filtro de consulta de gastos y su resumen (período, categorías, personas,
/// sesiones y texto libre). Personas y sesiones permiten multi-selección.
final class ExpenseFilterParams extends Equatable {
  const ExpenseFilterParams({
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

final class CreateExpenseCategoryParams extends Equatable {
  const CreateExpenseCategoryParams({
    required this.name,
    this.code,
    this.description,
    this.isActive = true,
  });

  final String name;
  final String? code;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [name, code, description, isActive];
}

final class UpdateExpenseCategoryParams extends Equatable {
  const UpdateExpenseCategoryParams({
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

/// Contrato puro del dominio para gastos y sus categorías.
abstract interface class ExpensesRepository {
  Future<Result<List<Expense>>> getExpenses(ExpenseFilterParams filter);
  Future<Result<ExpenseSummary>> getExpenseSummary(ExpenseFilterParams filter);
  Future<Result<Expense>> createExpense(CreateExpenseParams params);
  Future<Result<Expense>> updateExpense(UpdateExpenseParams params);
  Future<Result<void>> deleteExpense(String id);

  Future<Result<List<ExpenseCategory>>> getExpenseCategories({
    bool onlyActive = false,
  });
  Future<Result<List<String>>> getExpenseCategoryCodes();
  Future<Result<ExpenseCategory>> createExpenseCategory(
    CreateExpenseCategoryParams params,
  );
  Future<Result<ExpenseCategory>> updateExpenseCategory(
    UpdateExpenseCategoryParams params,
  );
}
