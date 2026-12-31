import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/person.dart';
import '../repositories/catalogs_repository.dart';

class GetPeopleUseCase {
  const GetPeopleUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<List<Person>>> call({bool onlyActive = false}) {
    return _repository.getPeople(onlyActive: onlyActive);
  }
}

class CreatePersonUseCase {
  const CreatePersonUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Person>> call(CreatePersonParams params) async {
    final trimmedName = params.name.trim();
    if (trimmedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre completo de la persona es obligatorio.'),
      );
    }
    final normalizedAlias = _normalizeOptional(params.alias);
    return _repository.createPerson(
      CreatePersonParams(
        name: trimmedName,
        alias: normalizedAlias,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdatePersonUseCase {
  const UpdatePersonUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Person>> call(UpdatePersonParams params) async {
    final trimmedName = params.name.trim();
    if (trimmedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre completo de la persona es obligatorio.'),
      );
    }
    final normalizedAlias = _normalizeOptional(params.alias);
    return _repository.updatePerson(
      UpdatePersonParams(
        id: params.id,
        name: trimmedName,
        alias: normalizedAlias,
        isActive: params.isActive,
      ),
    );
  }
}

String? _normalizeOptional(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}
