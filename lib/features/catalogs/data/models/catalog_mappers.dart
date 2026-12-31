import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/money_mapper.dart';
import '../../../../core/database/converters/quantity_mapper.dart';
import '../../../../core/database/daos/catalogs_dao.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_package.dart';
import '../../domain/repositories/catalogs_repository.dart';

/// Mappers puros entre filas Drift (`*Data`), `*DaoParams` y Entities de catálogos.
abstract final class CatalogMappers {
  static Category categoryFromData(CategoryData data) {
    return Category(
      id: data.id,
      code: data.code,
      name: data.name,
      isActive: data.isActive,
    );
  }

  static CreateCategoryDaoParams toCreateCategoryDaoParams(
    CreateCategoryParams params, {
    required String resolvedCode,
  }) {
    return CreateCategoryDaoParams(
      code: resolvedCode,
      name: params.name,
      isActive: params.isActive,
    );
  }

  static UpdateCategoryDaoParams toUpdateCategoryDaoParams(
    UpdateCategoryParams params,
  ) {
    return UpdateCategoryDaoParams(
      id: params.id,
      code: params.code,
      name: params.name,
      isActive: params.isActive,
    );
  }

  static ProductPackage productPackageFromData(ProductPackageData data) {
    return ProductPackage(
      id: data.id,
      productId: data.productId,
      name: data.name,
      quantityPerPackage: QuantityMapper.fromThousandths(
        data.quantityPerPackageThousandths,
      ),
    );
  }

  static Product productFromData(
    ProductData data, {
    List<ProductPackageData> packageRows = const [],
  }) {
    final mappedPackages = packageRows
        .map(productPackageFromData)
        .toList(growable: false);
    return Product(
      id: data.id,
      categoryId: data.categoryId,
      sku: data.sku,
      name: data.name,
      baseUnit: data.baseUnit,
      allowDecimals: data.allowDecimals,
      packageName: data.packageName,
      quantityPerPackage: data.quantityPerPackageThousandths == null
          ? null
          : QuantityMapper.fromThousandths(data.quantityPerPackageThousandths!),
      salePrice: data.salePriceCents == null
          ? null
          : MoneyMapper.fromCents(data.salePriceCents!),
      packages: mappedPackages,
      isActive: data.isActive,
    );
  }

  static List<ProductPackageDaoItem> _toPackageDaoItems({
    required List<ProductPackage> packages,
    required String? legacyName,
    required Quantity? legacyQty,
  }) {
    if (packages.isNotEmpty) {
      return packages
          .map(
            (p) => ProductPackageDaoItem(
              name: p.name.trim(),
              quantityPerPackageThousandths: QuantityMapper.toThousandths(
                p.quantityPerPackage,
              ),
            ),
          )
          .toList(growable: false);
    }
    if (legacyName != null &&
        legacyName.trim().isNotEmpty &&
        legacyQty != null &&
        legacyQty.isPositive) {
      return [
        ProductPackageDaoItem(
          name: legacyName.trim(),
          quantityPerPackageThousandths: QuantityMapper.toThousandths(
            legacyQty,
          ),
        ),
      ];
    }
    return const [];
  }

  static CreateProductDaoParams toCreateProductDaoParams(
    CreateProductParams params, {
    required String resolvedSku,
  }) {
    final daoPackages = _toPackageDaoItems(
      packages: params.packages,
      legacyName: params.packageName,
      legacyQty: params.quantityPerPackage,
    );
    return CreateProductDaoParams(
      categoryId: params.categoryId,
      sku: resolvedSku,
      name: params.name,
      baseUnit: params.baseUnit,
      allowDecimals: params.allowDecimals,
      packageName: params.packageName,
      quantityPerPackageThousandths: params.quantityPerPackage == null
          ? null
          : QuantityMapper.toThousandths(params.quantityPerPackage!),
      salePriceCents: params.salePrice == null
          ? null
          : MoneyMapper.toCents(params.salePrice!),
      packages: daoPackages,
      isActive: params.isActive,
    );
  }

  static UpdateProductDaoParams toUpdateProductDaoParams(
    UpdateProductParams params, {
    required String resolvedSku,
  }) {
    final daoPackages = _toPackageDaoItems(
      packages: params.packages,
      legacyName: params.packageName,
      legacyQty: params.quantityPerPackage,
    );
    return UpdateProductDaoParams(
      id: params.id,
      categoryId: params.categoryId,
      sku: resolvedSku,
      name: params.name,
      baseUnit: params.baseUnit,
      allowDecimals: params.allowDecimals,
      packageName: params.packageName,
      quantityPerPackageThousandths: params.quantityPerPackage == null
          ? null
          : QuantityMapper.toThousandths(params.quantityPerPackage!),
      salePriceCents: params.salePrice == null
          ? null
          : MoneyMapper.toCents(params.salePrice!),
      packages: daoPackages,
      isActive: params.isActive,
    );
  }

  static Person personFromData(PersonData data) {
    return Person(
      id: data.id,
      name: data.name,
      alias: data.alias,
      canAttend: data.canAttend,
      isActive: data.isActive,
    );
  }

  static CreatePersonDaoParams toCreatePersonDaoParams(
    CreatePersonParams params,
  ) {
    return CreatePersonDaoParams(
      name: params.name,
      alias: params.alias,
      canAttend: params.canAttend,
      isActive: params.isActive,
    );
  }

  static UpdatePersonDaoParams toUpdatePersonDaoParams(
    UpdatePersonParams params,
  ) {
    return UpdatePersonDaoParams(
      id: params.id,
      name: params.name,
      alias: params.alias,
      canAttend: params.canAttend,
      isActive: params.isActive,
    );
  }
}
