import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/money_mapper.dart';
import '../../../../core/database/daos/expenses_dao.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/repositories/expenses_repository.dart';

/// Mappers puros entre filas Drift (`*Data` / `*DaoRow`), `*DaoParams` y
/// Entities de gastos.
abstract final class ExpenseMappers {
  static ExpenseCategory expenseCategoryFromData(ExpenseCategoryData data) {
    return ExpenseCategory(
      id: data.id,
      code: data.code,
      name: data.name,
      description: data.description,
      isActive: data.isActive,
      isSystem: data.isSystem,
      createdAt: data.createdAt,
    );
  }

  static CreateExpenseCategoryDaoParams toCreateExpenseCategoryDaoParams(
    CreateExpenseCategoryParams params, {
    required String resolvedCode,
    required DateTime createdAt,
  }) {
    return CreateExpenseCategoryDaoParams(
      code: resolvedCode,
      name: params.name,
      description: params.description,
      isActive: params.isActive,
      createdAt: createdAt,
    );
  }

  static UpdateExpenseCategoryDaoParams toUpdateExpenseCategoryDaoParams(
    UpdateExpenseCategoryParams params,
  ) {
    return UpdateExpenseCategoryDaoParams(
      id: params.id,
      code: params.code,
      name: params.name,
      description: params.description,
      isActive: params.isActive,
    );
  }

  static Expense expenseFromRow(ExpenseDaoRow row) {
    return Expense(
      id: row.id,
      concept: row.concept,
      amount: MoneyMapper.fromCents(row.amountCents),
      categoryId: row.categoryId,
      categoryCode: row.categoryCode,
      categoryName: row.categoryName,
      servicePointId: row.servicePointId,
      personId: row.personId,
      personName: _displayName(row.personName, row.personAlias),
      registeredByPersonId: row.registeredByPersonId,
      registeredByName: _displayName(
        row.registeredByName,
        row.registeredByAlias,
      ),
      sessionId: row.sessionId,
      sessionOpenedAt: row.sessionOpenedAt,
      sessionClosedAt: row.sessionClosedAt,
      note: row.note,
      createdAt: row.createdAt,
    );
  }

  static CreateExpenseDaoParams toCreateExpenseDaoParams(
    CreateExpenseParams params,
  ) {
    return CreateExpenseDaoParams(
      concept: params.concept,
      amountCents: MoneyMapper.toCents(params.amount),
      categoryId: params.categoryId,
      servicePointId: params.servicePointId,
      personId: params.personId,
      registeredByPersonId: params.registeredByPersonId,
      note: params.note,
      createdAt: params.createdAt,
    );
  }

  static UpdateExpenseDaoParams toUpdateExpenseDaoParams(
    UpdateExpenseParams params,
  ) {
    return UpdateExpenseDaoParams(
      id: params.id,
      concept: params.concept,
      amountCents: MoneyMapper.toCents(params.amount),
      categoryId: params.categoryId,
      personId: params.personId,
      registeredByPersonId: params.registeredByPersonId,
      note: params.note,
    );
  }

  static ExpenseFilterDaoParams toExpenseFilterDaoParams(
    ExpenseFilterParams params,
  ) {
    return ExpenseFilterDaoParams(
      servicePointId: params.servicePointId,
      categoryIds: params.categoryIds,
      personIds: params.personIds,
      sessionIds: params.sessionIds,
      fromDate: params.fromDate,
      toDate: params.toDate,
      searchText: params.searchText,
    );
  }

  /// Construye el resumen total + desglose por categoría a partir del GROUP BY.
  static ExpenseSummary summaryFromCategoryTotals(
    List<ExpenseCategoryTotalDaoRow> rows, {
    required Map<String, String> categoryNames,
  }) {
    var totalCents = 0;
    var totalCount = 0;
    final byCategory = <ExpenseCategoryTotal>[];
    for (final row in rows) {
      totalCents += row.totalAmountCents;
      totalCount += row.count;
      byCategory.add(
        ExpenseCategoryTotal(
          categoryId: row.categoryId,
          categoryName: categoryNames[row.categoryId] ?? 'Sin categoría',
          totalAmount: MoneyMapper.fromCents(row.totalAmountCents),
          count: row.count,
        ),
      );
    }
    return ExpenseSummary(
      totalAmount: MoneyMapper.fromCents(totalCents),
      count: totalCount,
      byCategory: byCategory,
    );
  }

  static String? _displayName(String? name, String? alias) {
    final cleanAlias = alias?.trim();
    if (cleanAlias != null && cleanAlias.isNotEmpty) return cleanAlias;
    final cleanName = name?.trim();
    if (cleanName != null && cleanName.isNotEmpty) return cleanName;
    return null;
  }
}
