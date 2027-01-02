import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../entities/category.dart';
import '../repositories/catalogs_repository.dart';
import '../utils/category_code_generator.dart';

String? _normalizeDescription(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

ValidationFailure? _validateDescription(String? description) {
  if (description != null && description.length > 120) {
    return const ValidationFailure(
      'La descripción no puede superar los 120 caracteres.',
    );
  }
  return null;
}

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
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre de la categoría es obligatorio.'),
      );
    }
    final description = _normalizeDescription(params.description);
    final descriptionError = _validateDescription(description);
    if (descriptionError != null) {
      return FailureResult(descriptionError);
    }
    final normalizedCode = params.code == null
        ? null
        : CategoryCodeGenerator.normalize(params.code!);
    return _repository.createCategory(
      CreateCategoryParams(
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

class UpdateCategoryUseCase {
  const UpdateCategoryUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Category>> call(UpdateCategoryParams params) async {
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre de la categoría es obligatorio.'),
      );
    }
    final description = _normalizeDescription(params.description);
    final descriptionError = _validateDescription(description);
    if (descriptionError != null) {
      return FailureResult(descriptionError);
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
        name: normalizedName,
        description: description,
        isActive: params.isActive,
      ),
    );
  }
}
