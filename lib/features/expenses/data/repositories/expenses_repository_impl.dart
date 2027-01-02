import 'package:drift/native.dart';

import '../../../../core/database/daos/expenses_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../../domain/utils/expense_category_code_generator.dart';
import '../models/expense_mappers.dart';

/// Implementación local de [ExpensesRepository] respaldada por [ExpensesDao].
final class ExpensesRepositoryImpl implements ExpensesRepository {
  ExpensesRepositoryImpl(this._dao);

  final ExpensesDao _dao;

  @override
  Future<Result<List<Expense>>> getExpenses(ExpenseFilterParams filter) async {
    try {
      final rows = await _dao.getExpenses(
        ExpenseMappers.toExpenseFilterDaoParams(filter),
      );
      return Success(
        rows.map(ExpenseMappers.expenseFromRow).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<ExpenseSummary>> getExpenseSummary(
    ExpenseFilterParams filter,
  ) async {
    try {
      final (totalRows, categories) = await (
        _dao.getExpenseCategoryTotals(
          ExpenseMappers.toExpenseFilterDaoParams(filter),
        ),
        _dao.getExpenseCategories(),
      ).wait;
      final categoryNames = {
        for (final category in categories) category.id: category.name,
      };
      return Success(
        ExpenseMappers.summaryFromCategoryTotals(
          totalRows,
          categoryNames: categoryNames,
        ),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<Expense>> createExpense(CreateExpenseParams params) async {
    try {
      final created = await _dao.insertExpense(
        ExpenseMappers.toCreateExpenseDaoParams(params),
      );
      final row = await _dao.getExpenseById(created.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el gasto recién creado.'),
        );
      }
      return Success(ExpenseMappers.expenseFromRow(row));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<Expense>> updateExpense(UpdateExpenseParams params) async {
    try {
      final updated = await _dao.updateExpense(
        ExpenseMappers.toUpdateExpenseDaoParams(params),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se encontró el gasto seleccionado.'),
        );
      }
      final row = await _dao.getExpenseById(params.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el gasto seleccionado.'),
        );
      }
      return Success(ExpenseMappers.expenseFromRow(row));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<void>> deleteExpense(String id) async {
    try {
      final deleted = await _dao.deleteExpense(id);
      if (!deleted) {
        return const FailureResult(
          NotFoundFailure('No se encontró el gasto seleccionado.'),
        );
      }
      return const Success(null);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<ExpenseCategory>>> getExpenseCategories({
    bool onlyActive = false,
  }) async {
    try {
      final rows = await _dao.getExpenseCategories(onlyActive: onlyActive);
      return Success(
        rows
            .map(ExpenseMappers.expenseCategoryFromData)
            .toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<String>>> getExpenseCategoryCodes() async {
    try {
      return Success(await _dao.getExpenseCategoryCodes());
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<ExpenseCategory>> createExpenseCategory(
    CreateExpenseCategoryParams params,
  ) async {
    try {
      final existingCategories = await _dao.getExpenseCategories();
      final targetName = params.name.trim().toLowerCase();
      if (existingCategories.any(
        (c) => c.name.trim().toLowerCase() == targetName,
      )) {
        return const FailureResult(
          ValidationFailure('Ya existe una categoría de gasto con ese nombre.'),
        );
      }

      final normalizedExisting = existingCategories
          .map((c) => ExpenseCategoryCodeGenerator.normalize(c.code))
          .toSet();
      final nextSequence = ExpenseCategoryCodeGenerator.nextGlobalSequence(
        normalizedExisting,
      );
      final rawProvided = params.code == null
          ? ''
          : ExpenseCategoryCodeGenerator.normalize(params.code!);

      final resolvedCode = ExpenseCategoryCodeGenerator.resolveCode(
        name: params.name,
        providedCode: rawProvided,
        nextSequence: nextSequence,
        existingCodes: normalizedExisting,
      );
      if (resolvedCode == null) {
        return const FailureResult(
          ValidationFailure(
            'Ese código ya existe. Agrega una letra más o modifica la referencia del código.',
          ),
        );
      }

      final created = await _dao.insertExpenseCategory(
        ExpenseMappers.toCreateExpenseCategoryDaoParams(
          params,
          resolvedCode: resolvedCode,
          createdAt: DateTime.now().toUtc(),
        ),
      );
      return Success(ExpenseMappers.expenseCategoryFromData(created));
    } catch (error) {
      return FailureResult(_mapCategoryUniqueError(error));
    }
  }

  @override
  Future<Result<ExpenseCategory>> updateExpenseCategory(
    UpdateExpenseCategoryParams params,
  ) async {
    try {
      final current = await _dao.getExpenseCategoryById(params.id);
      if (current == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró la categoría de gasto seleccionada.'),
        );
      }
      if (current.isSystem &&
          (current.code != params.code ||
              current.name != params.name ||
              current.description != params.description)) {
        return const FailureResult(
          ValidationFailure(
            'Este registro es del sistema y no se puede editar; solo puedes desactivarlo.',
          ),
        );
      }
      final updated = await _dao.updateExpenseCategory(
        ExpenseMappers.toUpdateExpenseCategoryDaoParams(params),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se encontró la categoría de gasto seleccionada.'),
        );
      }
      final row = await _dao.getExpenseCategoryById(params.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró la categoría de gasto seleccionada.'),
        );
      }
      return Success(ExpenseMappers.expenseCategoryFromData(row));
    } catch (error) {
      return FailureResult(_mapCategoryUniqueError(error));
    }
  }

  Failure _mapCategoryUniqueError(Object error) {
    if (error is SqliteException) {
      final upper = error.message.toUpperCase();
      if (upper.contains('UNIQUE') && upper.contains('CODE')) {
        return const ValidationFailure(
          'Ese código ya existe. Agrega una letra más o modifica la referencia del código.',
        );
      }
    }
    return _mapError(
      error,
      uniqueMessage: 'Ya existe una categoría de gasto con ese nombre.',
    );
  }

  Failure _mapError(
    Object error, {
    String uniqueMessage = 'Ya existe un registro con ese valor.',
    String foreignKeyMessage =
        'La categoría, persona o punto de servicio seleccionado no existe.',
  }) {
    if (error is ArgumentError) {
      return ValidationFailure(error.message?.toString() ?? 'Datos inválidos.');
    }
    if (error is StateError) {
      return ValidationFailure(error.message);
    }
    if (error is SqliteException) {
      final message = error.message.toUpperCase();
      if (message.contains('UNIQUE')) {
        return ValidationFailure(uniqueMessage);
      }
      if (message.contains('FOREIGN KEY')) {
        return ValidationFailure(foreignKeyMessage);
      }
      return DatabaseFailure('Error de base de datos: ${error.message}');
    }
    return UnexpectedFailure('Ocurrió un error inesperado: $error');
  }
}
