import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/expense.dart';
import '../entities/expense_summary.dart';
import '../repositories/expenses_repository.dart';

class GetExpensesUseCase {
  const GetExpensesUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<List<Expense>>> call(ExpenseFilterParams filter) {
    if (filter.servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getExpenses(filter);
  }
}

class GetExpenseSummaryUseCase {
  const GetExpenseSummaryUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<ExpenseSummary>> call(ExpenseFilterParams filter) {
    if (filter.servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getExpenseSummary(filter);
  }
}

class CreateExpenseUseCase {
  const CreateExpenseUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<Expense>> call(CreateExpenseParams params) async {
    final normalizedConcept = params.concept.trim();
    if (normalizedConcept.isEmpty) {
      return const FailureResult(
        ValidationFailure('El concepto del gasto es obligatorio.'),
      );
    }
    if (params.amount.isZero || params.amount.isNegative) {
      return const FailureResult(
        ValidationFailure('El monto del gasto debe ser mayor a cero.'),
      );
    }
    if (params.categoryId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona una categoría de gasto.'),
      );
    }
    if (params.servicePointId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona un punto de servicio válido.'),
      );
    }
    return _repository.createExpense(
      CreateExpenseParams(
        concept: normalizedConcept,
        amount: params.amount,
        categoryId: params.categoryId,
        servicePointId: params.servicePointId,
        personId: params.personId,
        registeredByPersonId: params.registeredByPersonId,
        note: _normalizeNote(params.note),
        createdAt: params.createdAt,
      ),
    );
  }
}

class UpdateExpenseUseCase {
  const UpdateExpenseUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<Expense>> call(UpdateExpenseParams params) async {
    if (params.id.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('El gasto seleccionado no es válido.'),
      );
    }
    final normalizedConcept = params.concept.trim();
    if (normalizedConcept.isEmpty) {
      return const FailureResult(
        ValidationFailure('El concepto del gasto es obligatorio.'),
      );
    }
    if (params.amount.isZero || params.amount.isNegative) {
      return const FailureResult(
        ValidationFailure('El monto del gasto debe ser mayor a cero.'),
      );
    }
    if (params.categoryId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona una categoría de gasto.'),
      );
    }
    return _repository.updateExpense(
      UpdateExpenseParams(
        id: params.id,
        concept: normalizedConcept,
        amount: params.amount,
        categoryId: params.categoryId,
        personId: params.personId,
        registeredByPersonId: params.registeredByPersonId,
        note: _normalizeNote(params.note),
      ),
    );
  }
}

class DeleteExpenseUseCase {
  const DeleteExpenseUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<void>> call(String id) {
    if (id.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('El gasto seleccionado no es válido.'),
        ),
      );
    }
    return _repository.deleteExpense(id);
  }
}

String? _normalizeNote(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}
