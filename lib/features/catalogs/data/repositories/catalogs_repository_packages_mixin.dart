part of 'catalogs_repository_impl.dart';

/// Operaciones del catálogo global de presentaciones separadas para mantener
/// el repositorio principal dentro del límite de tamaño por archivo.
mixin _PackagesCatalogMixin {
  CatalogsDao get _dao;

  Failure _mapError(Object error, {String uniqueMessage});

  Failure _mapPackageUniqueError(Object error) {
    return _mapError(
      error,
      uniqueMessage: 'Ya existe una presentación con ese nombre.',
    );
  }

  Future<Result<List<Package>>> getPackages({bool onlyActive = false}) async {
    try {
      final rows = await _dao.getPackages(onlyActive: onlyActive);
      return Success(
        rows.map(CatalogMappers.packageFromData).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  Future<Result<Package>> createPackage(CreatePackageParams params) async {
    try {
      final existing = await _dao.getPackages();
      final targetName = params.name.trim().toLowerCase();
      if (existing.any((p) => p.name.trim().toLowerCase() == targetName)) {
        return const FailureResult(
          ValidationFailure('Ya existe una presentación con ese nombre.'),
        );
      }
      final created = await _dao.insertPackage(
        CatalogMappers.toCreatePackageDaoParams(params),
      );
      return Success(CatalogMappers.packageFromData(created));
    } catch (error) {
      return FailureResult(_mapPackageUniqueError(error));
    }
  }

  Future<Result<Package>> updatePackage(UpdatePackageParams params) async {
    try {
      final existing = await _dao.getPackages();
      final targetName = params.name.trim().toLowerCase();
      if (existing.any(
        (p) => p.id != params.id && p.name.trim().toLowerCase() == targetName,
      )) {
        return const FailureResult(
          ValidationFailure('Ya existe una presentación con ese nombre.'),
        );
      }
      final updated = await _dao.updatePackage(
        CatalogMappers.toUpdatePackageDaoParams(params),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se encontró la presentación seleccionada.'),
        );
      }
      final row = await _dao.getPackageById(params.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró la presentación seleccionada.'),
        );
      }
      return Success(CatalogMappers.packageFromData(row));
    } catch (error) {
      return FailureResult(_mapPackageUniqueError(error));
    }
  }
}
