import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../entities/package.dart';
import '../repositories/catalogs_repository.dart';

String? _normalizeDescription(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

class GetPackagesUseCase {
  const GetPackagesUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<List<Package>>> call({bool onlyActive = false}) {
    return _repository.getPackages(onlyActive: onlyActive);
  }
}

class CreatePackageUseCase {
  const CreatePackageUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Package>> call(CreatePackageParams params) async {
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre de la presentación es obligatorio.'),
      );
    }
    final description = _normalizeDescription(params.description);
    if (description != null && description.length > 120) {
      return const FailureResult(
        ValidationFailure(
          'La descripción no puede superar los 120 caracteres.',
        ),
      );
    }
    return _repository.createPackage(
      CreatePackageParams(
        name: normalizedName,
        description: description,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdatePackageUseCase {
  const UpdatePackageUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Package>> call(UpdatePackageParams params) async {
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre de la presentación es obligatorio.'),
      );
    }
    final description = _normalizeDescription(params.description);
    if (description != null && description.length > 120) {
      return const FailureResult(
        ValidationFailure(
          'La descripción no puede superar los 120 caracteres.',
        ),
      );
    }
    return _repository.updatePackage(
      UpdatePackageParams(
        id: params.id,
        name: normalizedName,
        description: description,
        isActive: params.isActive,
      ),
    );
  }
}
