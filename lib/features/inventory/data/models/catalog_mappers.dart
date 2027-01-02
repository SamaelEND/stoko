import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/money_mapper.dart';
import '../../../../core/database/converters/quantity_mapper.dart';
import '../../../../core/database/daos/catalogs_dao.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/package.dart';
import '../../../people/domain/entities/person.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_package.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/repositories/catalogs_repository.dart';

/// Mappers puros entre filas Drift (`*Data`), `*DaoParams` y Entities de catálogos.
abstract final class CatalogMappers {
  static Category categoryFromData(CategoryData data) {
    return Category(
      id: data.id,
      code: data.code,
      name: data.name,
      description: data.description,
      isActive: data.isActive,
      isSystem: data.isSystem,
    );
  }

  static CreateCategoryDaoParams toCreateCategoryDaoParams(
    CreateCategoryParams params, {
    required String resolvedCode,
  }) {
    return CreateCategoryDaoParams(
      code: resolvedCode,
      name: params.name,
      description: params.description,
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
      description: params.description,
      isActive: params.isActive,
    );
  }

  static Package packageFromData(PackageData data) {
    return Package(
      id: data.id,
      name: data.name,
      description: data.description,
      isActive: data.isActive,
      isSystem: data.isSystem,
    );
  }

  static CreatePackageDaoParams toCreatePackageDaoParams(
    CreatePackageParams params,
  ) {
    return CreatePackageDaoParams(
      name: params.name,
      description: params.description,
      isActive: params.isActive,
    );
  }

  static UpdatePackageDaoParams toUpdatePackageDaoParams(
    UpdatePackageParams params,
  ) {
    return UpdatePackageDaoParams(
      id: params.id,
      name: params.name,
      description: params.description,
      isActive: params.isActive,
    );
  }

  static ProductPackage productPackageFromData(
    ProductPackageData data, {
    required String name,
  }) {
    return ProductPackage(
      id: data.id,
      productId: data.productId,
      packageId: data.packageId,
      name: name,
      quantityPerPackage: QuantityMapper.fromThousandths(
        data.quantityPerPackageThousandths,
      ),
    );
  }

  static Product productFromData(
    ProductData data, {
    List<ProductPackageData> packageRows = const [],
    Map<String, String> packageNamesById = const {},
    List<ProductVariant> variants = const [],
    List<String> optionalAttributeIds = const [],
  }) {
    final mappedPackages = packageRows
        .map(
          (row) => productPackageFromData(
            row,
            name: packageNamesById[row.packageId] ?? '',
          ),
        )
        .toList(growable: false);
    return Product(
      id: data.id,
      categoryId: data.categoryId,
      sku: data.sku,
      name: data.name,
      baseUnit: data.baseUnit,
      allowDecimals: data.allowDecimals,
      salePrice: data.salePriceCents == null
          ? null
          : MoneyMapper.fromCents(data.salePriceCents!),
      packages: mappedPackages,
      variants: variants,
      optionalAttributeIds: optionalAttributeIds,
      trackStockByVariant: data.trackStockByVariant,
      isActive: data.isActive,
    );
  }

  static CreateProductDaoParams toCreateProductDaoParams(
    CreateProductParams params, {
    required String resolvedSku,
  }) {
    return CreateProductDaoParams(
      categoryId: params.categoryId,
      sku: resolvedSku,
      name: params.name,
      baseUnit: params.baseUnit,
      allowDecimals: params.allowDecimals,
      isActive: params.isActive,
    );
  }

  static UpdateProductDaoParams toUpdateProductDaoParams(
    UpdateProductParams params, {
    required String resolvedSku,
  }) {
    return UpdateProductDaoParams(
      id: params.id,
      categoryId: params.categoryId,
      sku: resolvedSku,
      name: params.name,
      baseUnit: params.baseUnit,
      allowDecimals: params.allowDecimals,
      isActive: params.isActive,
    );
  }

  static UpdateProductSalePriceDaoParams toUpdateProductSalePriceDaoParams(
    UpdateProductSalePriceParams params,
  ) {
    final salePrice = params.salePrice;
    return UpdateProductSalePriceDaoParams(
      id: params.id,
      salePriceCents: salePrice == null ? null : MoneyMapper.toCents(salePrice),
    );
  }

  static UpdateProductPackagesDaoParams toUpdateProductPackagesDaoParams(
    UpdateProductPackagesParams params,
  ) {
    return UpdateProductPackagesDaoParams(
      productId: params.productId,
      packages: params.packages
          .map(
            (pkg) => ProductPackageDaoItem(
              packageId: pkg.packageId,
              quantityPerPackageThousandths: QuantityMapper.toThousandths(
                pkg.quantityPerPackage,
              ),
            ),
          )
          .toList(growable: false),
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
