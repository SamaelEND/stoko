import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../entities/person.dart';
import '../../../inventory/domain/repositories/catalogs_repository.dart';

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
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre completo de la persona es obligatorio.'),
      );
    }
    final normalizedAlias = TextNormalizer.toTitleCaseOrNull(params.alias);
    return _repository.createPerson(
      CreatePersonParams(
        name: normalizedName,
        alias: normalizedAlias,
        canAttend: params.canAttend,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdatePersonUseCase {
  const UpdatePersonUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Person>> call(UpdatePersonParams params) async {
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre completo de la persona es obligatorio.'),
      );
    }
    final normalizedAlias = TextNormalizer.toTitleCaseOrNull(params.alias);
    return _repository.updatePerson(
      UpdatePersonParams(
        id: params.id,
        name: normalizedName,
        alias: normalizedAlias,
        canAttend: params.canAttend,
        isActive: params.isActive,
      ),
    );
  }
}
