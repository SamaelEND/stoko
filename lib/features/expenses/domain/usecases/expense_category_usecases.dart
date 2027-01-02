import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../inventory/domain/utils/category_code_generator.dart';
import '../entities/expense_category.dart';
import '../repositories/expenses_repository.dart';

class GetExpenseCategoriesUseCase {
  const GetExpenseCategoriesUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<List<ExpenseCategory>>> call({bool onlyActive = false}) {
    return _repository.getExpenseCategories(onlyActive: onlyActive);
  }
}

class GetExpenseCategoryCodesUseCase {
  const GetExpenseCategoryCodesUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<List<String>>> call() {
    return _repository.getExpenseCategoryCodes();
  }
}

class CreateExpenseCategoryUseCase {
  const CreateExpenseCategoryUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<ExpenseCategory>> call(
    CreateExpenseCategoryParams params,
  ) async {
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre de la categoría es obligatorio.'),
      );
    }
    final normalizedCode = params.code == null
        ? null
        : CategoryCodeGenerator.normalize(params.code!);
    final description = _normalizeDescription(params.description);
    if (description != null && description.length > _maxDescriptionLength) {
      return const FailureResult(
        ValidationFailure(
          'La descripción no puede exceder $_maxDescriptionLength caracteres.',
        ),
      );
    }
    return _repository.createExpenseCategory(
      CreateExpenseCategoryParams(
        name: normalizedName,
        code: (normalizedCode == null || normalizedCode.isEmpty)
            ? null
            : normalizedCode,
        description: description,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdateExpenseCategoryUseCase {
  const UpdateExpenseCategoryUseCase(this._repository);

  final ExpensesRepository _repository;

  Future<Result<ExpenseCategory>> call(
    UpdateExpenseCategoryParams params,
  ) async {
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre de la categoría es obligatorio.'),
      );
    }
    final normalizedCode = CategoryCodeGenerator.normalize(params.code);
    if (normalizedCode.isEmpty) {
      return const FailureResult(
        ValidationFailure('El código de la categoría es obligatorio.'),
      );
    }
    final description = _normalizeDescription(params.description);
    if (description != null && description.length > _maxDescriptionLength) {
      return const FailureResult(
        ValidationFailure(
          'La descripción no puede exceder $_maxDescriptionLength caracteres.',
        ),
      );
    }
    return _repository.updateExpenseCategory(
      UpdateExpenseCategoryParams(
        id: params.id,
        code: normalizedCode,
        name: normalizedName,
        description: description,
        isActive: params.isActive,
      ),
    );
  }
}

/// Límite de longitud de la descripción opcional de una categoría de gasto.
const int _maxDescriptionLength = 120;

/// Recorta, colapsa espacios y convierte descripciones vacías en `null`.
String? _normalizeDescription(String? raw) {
  if (raw == null) return null;
  final collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  return collapsed.isEmpty ? null : collapsed;
}
