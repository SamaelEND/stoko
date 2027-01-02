import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/catalogs_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/package.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/catalogs_repository.dart';
import '../../domain/utils/category_code_generator.dart';
import '../../domain/utils/product_sku_generator.dart';
import '../models/catalog_mappers.dart';
import '../models/variant_mappers.dart';

part 'catalogs_repository_packages_mixin.dart';

/// Implementación local de [CatalogsRepository] respaldada por [CatalogsDao].
class CatalogsRepositoryImpl
    with _PackagesCatalogMixin
    implements CatalogsRepository {
  CatalogsRepositoryImpl(this._dao, {this.preferences});

  static const String _lastProductCategoryKey =
      'stoko_last_selected_product_category_id';

  @override
  final CatalogsDao _dao;
  final SharedPreferences? preferences;

  int? _inMemoryLastProductCategoryId;

  @override
  Future<Result<List<Category>>> getCategories({
    bool onlyActive = false,
  }) async {
    try {
      final rows = await _dao.getCategories(onlyActive: onlyActive);
      return Success(
        rows.map(CatalogMappers.categoryFromData).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<String>>> getAllCategoryCodes() async {
    try {
      final codes = await _dao.getAllCategoryCodes();
      return Success(codes);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<Category>> createCategory(CreateCategoryParams params) async {
    try {
      final existingCategories = await _dao.getCategories();
      final targetName = params.name.trim().toLowerCase();
      if (existingCategories.any(
        (c) => c.name.trim().toLowerCase() == targetName,
      )) {
        return const FailureResult(
          ValidationFailure('Ya existe una categoría con ese nombre.'),
        );
      }

      final normalizedExisting = existingCategories
          .map((c) => CategoryCodeGenerator.normalize(c.code))
          .toSet();
      final nextSequence = CategoryCodeGenerator.nextGlobalSequence(
        normalizedExisting,
      );
      final rawProvided = params.code == null
          ? ''
          : CategoryCodeGenerator.normalize(params.code!);
      // Si el usuario ingresó solo letras sin número al final, se anexa el siguiente incremental.
      final providedCode = rawProvided.isEmpty
          ? ''
          : CategoryCodeGenerator.ensureTrailingSequence(
              rawProvided,
              nextSequence,
            );

      String resolvedCode;
      if (providedCode.isNotEmpty) {
        if (normalizedExisting.contains(providedCode)) {
          final prefix3 = CategoryCodeGenerator.extractPrefix(
            params.name,
            length: 3,
          );
          final suffixMatch = RegExp(r'-(\d+)$').firstMatch(providedCode);
          final matchesAutoPrefix3 =
              suffixMatch != null &&
              prefix3.isNotEmpty &&
              providedCode == '$prefix3-${suffixMatch.group(1)}';
          if (matchesAutoPrefix3) {
            final seq = int.tryParse(suffixMatch.group(1)!) ?? nextSequence;
            final fallback = CategoryCodeGenerator.suggestCode(
              categoryName: params.name,
              sequenceNumber: seq,
              existingCodes: normalizedExisting,
            );
            if (!fallback.hasCollision) {
              resolvedCode = fallback.code;
            } else {
              return const FailureResult(
                ValidationFailure(
                  'Ese código ya existe. Agrega una letra más o modifica la referencia del código.',
                ),
              );
            }
          } else {
            return const FailureResult(
              ValidationFailure(
                'Ese código ya existe. Agrega una letra más o modifica la referencia del código.',
              ),
            );
          }
        } else {
          resolvedCode = providedCode;
        }
      } else {
        final suggestion = CategoryCodeGenerator.suggestCode(
          categoryName: params.name,
          sequenceNumber: nextSequence,
          existingCodes: normalizedExisting,
        );
        if (suggestion.hasCollision) {
          return const FailureResult(
            ValidationFailure(
              'Ese código ya existe. Agrega una letra más o modifica la referencia del código.',
            ),
          );
        }
        resolvedCode = suggestion.code;
      }

      final created = await _dao.insertCategory(
        CatalogMappers.toCreateCategoryDaoParams(
          params,
          resolvedCode: resolvedCode,
        ),
      );
      return Success(CatalogMappers.categoryFromData(created));
    } catch (error) {
      return FailureResult(_mapCategoryUniqueError(error));
    }
  }

  @override
  Future<Result<Category>> updateCategory(UpdateCategoryParams params) async {
    try {
      final updated = await _dao.updateCategory(
        CatalogMappers.toUpdateCategoryDaoParams(params),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se encontró la categoría seleccionada.'),
        );
      }
      final row = await _dao.getCategoryById(params.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró la categoría seleccionada.'),
        );
      }
      return Success(CatalogMappers.categoryFromData(row));
    } catch (error) {
      return FailureResult(_mapCategoryUniqueError(error));
    }
  }

  @override
  Future<Result<List<Product>>> getProducts({
    bool onlyActive = false,
    int? categoryId,
  }) async {
    try {
      final variantsDao = _dao.attachedDatabase.variantsDao;
      final (
        rows,
        allPackages,
        catalogPackages,
        variantsByProduct,
        optAttrs,
      ) = await (
        _dao.getProducts(onlyActive: onlyActive, categoryId: categoryId),
        _dao.getAllProductPackages(),
        _dao.getPackages(),
        VariantMappers.loadVariantsByProduct(variantsDao),
        VariantMappers.loadOptionalAttributeIdsByProduct(variantsDao),
      ).wait;
      final packagesByProduct = <int, List<ProductPackageData>>{};
      for (final pkg in allPackages) {
        packagesByProduct.putIfAbsent(pkg.productId, () => []).add(pkg);
      }
      final packageNamesById = {for (final p in catalogPackages) p.id: p.name};
      return Success([
        for (final row in rows)
          CatalogMappers.productFromData(
            row,
            packageRows: packagesByProduct[row.id] ?? const [],
            packageNamesById: packageNamesById,
            variants: variantsByProduct[row.id] ?? const [],
            optionalAttributeIds: optAttrs[row.id] ?? const [],
          ),
      ]);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<String>>> getAllProductSkus() async {
    try {
      return Success(await _dao.getProductSkus());
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<Product>> createProduct(CreateProductParams params) async {
    try {
      final existingSkus = await _dao.getProductSkus();
      final normalizedExisting = existingSkus
          .map(ProductSkuGenerator.normalize)
          .toSet();
      final nextSeq = ProductSkuGenerator.nextGlobalSequence(existingSkus);
      final rawSku = params.sku?.trim() ?? '';

      late final String resolvedSku;
      if (rawSku.isEmpty) {
        resolvedSku = ProductSkuGenerator.nextIncrementalSku(
          productName: params.name,
          existingSkus: existingSkus,
        );
      } else {
        final candidate = ProductSkuGenerator.ensureTrailingSequence(
          rawSku,
          nextSeq,
        );
        if (normalizedExisting.contains(candidate)) {
          return const FailureResult(
            ValidationFailure(
              'Ese SKU ya existe. Modifica las letras o el número del SKU.',
            ),
          );
        }
        resolvedSku = candidate;
      }

      final created = await _dao.insertProduct(
        CatalogMappers.toCreateProductDaoParams(
          params,
          resolvedSku: resolvedSku,
        ),
      );
      return Success(await _mapProduct(created));
    } catch (error) {
      return FailureResult(_mapProductError(error));
    }
  }

  @override
  Future<Result<Product>> updateProduct(UpdateProductParams params) async {
    try {
      final existingRow = await _dao.getProductById(params.id);
      if (existingRow == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      final resolvedSku = params.sku.trim().isEmpty
          ? existingRow.sku
          : ProductSkuGenerator.normalize(params.sku);
      final updated = await _dao.updateProduct(
        CatalogMappers.toUpdateProductDaoParams(
          params,
          resolvedSku: resolvedSku,
        ),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      final row = await _dao.getProductById(params.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      return Success(await _mapProduct(row));
    } catch (error) {
      return FailureResult(_mapProductError(error));
    }
  }

  @override
  Future<Result<Product>> updateProductSalePrice(
    UpdateProductSalePriceParams params,
  ) async {
    try {
      final existingRow = await _dao.getProductById(params.id);
      if (existingRow == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      final updated = await _dao.updateProductSalePrice(
        CatalogMappers.toUpdateProductSalePriceDaoParams(params),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      final row = await _dao.getProductById(params.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      return Success(await _mapProduct(row));
    } catch (error) {
      return FailureResult(_mapProductError(error));
    }
  }

  @override
  Future<Result<Product>> updateProductPackages(
    UpdateProductPackagesParams params,
  ) async {
    try {
      final existingRow = await _dao.getProductById(params.productId);
      if (existingRow == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      await _dao.updateProductPackages(
        CatalogMappers.toUpdateProductPackagesDaoParams(params),
      );
      final row = await _dao.getProductById(params.productId);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el producto seleccionado.'),
        );
      }
      return Success(await _mapProduct(row));
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          foreignKeyMessage: 'Alguna presentación seleccionada no existe.',
        ),
      );
    }
  }

  Future<Product> _mapProduct(ProductData data) async {
    final vDao = _dao.attachedDatabase.variantsDao;
    final (pkgs, catalogPkgs, variants, optAttrs) = await (
      _dao.getProductPackages(data.id),
      _dao.getPackages(),
      VariantMappers.loadVariantsForProduct(vDao, data.id),
      vDao.getOptionalAttributeIdsForProduct(data.id),
    ).wait;
    return CatalogMappers.productFromData(
      data,
      packageRows: pkgs,
      packageNamesById: {for (final p in catalogPkgs) p.id: p.name},
      variants: variants,
      optionalAttributeIds: optAttrs,
    );
  }

  Failure _mapProductError(Object error) {
    final msg = error.toString();
    if (msg.contains('UNIQUE constraint failed') && msg.contains('sku')) {
      return const ValidationFailure(
        'Ese SKU ya existe. Modifica las letras o el número del SKU.',
      );
    }
    return _mapError(
      error,
      foreignKeyMessage: 'La categoría seleccionada no existe.',
    );
  }

  @override
  Future<Result<List<Person>>> getPeople({bool onlyActive = false}) async {
    try {
      final rows = await _dao.getPeople(onlyActive: onlyActive);
      return Success(
        rows.map(CatalogMappers.personFromData).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<Person>> createPerson(CreatePersonParams params) async {
    try {
      final created = await _dao.insertPerson(
        CatalogMappers.toCreatePersonDaoParams(params),
      );
      return Success(CatalogMappers.personFromData(created));
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          uniqueMessage: 'Ya existe una persona con ese nombre.',
        ),
      );
    }
  }

  @override
  Future<Result<Person>> updatePerson(UpdatePersonParams params) async {
    try {
      final updated = await _dao.updatePerson(
        CatalogMappers.toUpdatePersonDaoParams(params),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se encontró la persona seleccionada.'),
        );
      }
      final row = await _dao.getPersonById(params.id);
      if (row == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró la persona seleccionada.'),
        );
      }
      return Success(CatalogMappers.personFromData(row));
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          uniqueMessage: 'Ya existe una persona con ese nombre.',
        ),
      );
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
      uniqueMessage: 'Ya existe una categoría con ese nombre.',
    );
  }

  @override
  Future<int?> getLastSelectedProductCategoryId() async {
    if (preferences != null) {
      return preferences!.getInt(_lastProductCategoryKey);
    }
    return _inMemoryLastProductCategoryId;
  }

  @override
  Future<void> setLastSelectedProductCategoryId(int categoryId) async {
    _inMemoryLastProductCategoryId = categoryId;
    await preferences?.setInt(_lastProductCategoryKey, categoryId);
  }

  @override
  Failure _mapError(
    Object error, {
    String uniqueMessage = 'Ya existe un registro con ese valor.',
    String foreignKeyMessage = 'La referencia seleccionada no existe.',
  }) {
    if (error is ArgumentError) {
      return ValidationFailure(error.message?.toString() ?? 'Datos inválidos.');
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
