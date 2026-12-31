import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/category.dart';
import '../repositories/catalogs_repository.dart';
import '../utils/category_code_generator.dart';

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<List<Category>>> call({bool onlyActive = false}) {
    return _repository.getCategories(onlyActive: onlyActive);
  }
}

class GetCategoryCodesUseCase {
  const GetCategoryCodesUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<List<String>>> call() {
    return _repository.getAllCategoryCodes();
  }
}

class CreateCategoryUseCase {
  const CreateCategoryUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Category>> call(CreateCategoryParams params) async {
    final trimmedName = params.name.trim();
    if (trimmedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre de la categoría es obligatorio.'),
      );
    }
    final normalizedCode = params.code == null
        ? null
        : CategoryCodeGenerator.normalize(params.code!);
    return _repository.createCategory(
      CreateCategoryParams(
        name: trimmedName,
        code: (normalizedCode == null || normalizedCode.isEmpty)
            ? null
            : normalizedCode,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdateCategoryUseCase {
  const UpdateCategoryUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Category>> call(UpdateCategoryParams params) async {
    final trimmedName = params.name.trim();
    if (trimmedName.isEmpty) {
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
    return _repository.updateCategory(
      UpdateCategoryParams(
        id: params.id,
        code: normalizedCode,
        name: trimmedName,
        isActive: params.isActive,
      ),
    );
  }
}
