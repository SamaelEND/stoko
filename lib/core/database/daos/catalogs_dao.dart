import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';

import '../app_database.dart';
import '../tables/categories_table.dart';
import '../tables/people_table.dart';
import '../tables/product_packages_table.dart';
import '../tables/products_table.dart';
import '../../../features/catalogs/domain/utils/product_sku_generator.dart';

part 'catalogs_dao.g.dart';

final class CreateCategoryDaoParams extends Equatable {
  const CreateCategoryDaoParams({
    required this.code,
    required this.name,
    this.isActive = true,
  });

  final String code;
  final String name;
  final bool isActive;

  @override
  List<Object?> get props => [code, name, isActive];
}

final class UpdateCategoryDaoParams extends Equatable {
  const UpdateCategoryDaoParams({
    required this.id,
    required this.code,
    required this.name,
    required this.isActive,
  });

  final int id;
  final String code;
  final String name;
  final bool isActive;

  @override
  List<Object?> get props => [id, code, name, isActive];
}

final class ProductPackageDaoItem extends Equatable {
  const ProductPackageDaoItem({
    required this.name,
    required this.quantityPerPackageThousandths,
  });

  final String name;
  final int quantityPerPackageThousandths;

  @override
  List<Object?> get props => [name, quantityPerPackageThousandths];
}

final class CreateProductDaoParams extends Equatable {
  const CreateProductDaoParams({
    required this.categoryId,
    this.sku = '',
    required this.name,
    required this.baseUnit,
    this.allowDecimals = false,
    this.packageName,
    this.quantityPerPackageThousandths,
    this.salePriceCents,
    this.packages = const [],
    this.isActive = true,
  });

  final int categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final String? packageName;
  final int? quantityPerPackageThousandths;
  final int? salePriceCents;
  final List<ProductPackageDaoItem> packages;
  final bool isActive;

  @override
  List<Object?> get props => [
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
    packageName,
    quantityPerPackageThousandths,
    salePriceCents,
    packages,
    isActive,
  ];
}

final class UpdateProductDaoParams extends Equatable {
  const UpdateProductDaoParams({
    required this.id,
    required this.categoryId,
    required this.sku,
    required this.name,
    required this.baseUnit,
    required this.allowDecimals,
    this.packageName,
    this.quantityPerPackageThousandths,
    this.salePriceCents,
    this.packages = const [],
    required this.isActive,
  });

  final int id;
  final int categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final String? packageName;
  final int? quantityPerPackageThousandths;
  final int? salePriceCents;
  final List<ProductPackageDaoItem> packages;
  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
    packageName,
    quantityPerPackageThousandths,
    salePriceCents,
    packages,
    isActive,
  ];
}

final class CreatePersonDaoParams extends Equatable {
  const CreatePersonDaoParams({
    required this.name,
    this.alias,
    this.canAttend = true,
    this.isActive = true,
  });

  final String name;
  final String? alias;
  final bool canAttend;
  final bool isActive;

  @override
  List<Object?> get props => [name, alias, canAttend, isActive];
}

final class UpdatePersonDaoParams extends Equatable {
  const UpdatePersonDaoParams({
    required this.id,
    required this.name,
    this.alias,
    this.canAttend = true,
    required this.isActive,
  });

  final int id;
  final String name;
  final String? alias;
  final bool canAttend;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, alias, canAttend, isActive];
}

/// DAO para CRUD de categorías, productos, presentaciones y personal.
@DriftAccessor(tables: [Categories, Products, ProductPackages, People])
class CatalogsDao extends DatabaseAccessor<AppDatabase>
    with _$CatalogsDaoMixin {
  CatalogsDao(super.db);

  Future<List<CategoryData>> getCategories({bool onlyActive = false}) {
    final query = select(categories)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);
    if (onlyActive) {
      query.where((table) => table.isActive.equals(true));
    }
    return query.get();
  }

  Future<CategoryData?> getCategoryById(int id) {
    return (select(
      categories,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<List<String>> getAllCategoryCodes() async {
    final rows = await select(categories).get();
    return rows.map((row) => row.code).toList(growable: false);
  }

  Future<List<String>> getCategoryCodesByPrefix(String prefix) async {
    final rows = await (select(
      categories,
    )..where((table) => table.code.like('$prefix-%'))).get();
    return rows.map((row) => row.code).toList(growable: false);
  }

  Future<CategoryData> insertCategory(CreateCategoryDaoParams params) {
    return into(categories).insertReturning(
      CategoriesCompanion.insert(
        code: params.code,
        name: params.name,
        isActive: Value(params.isActive),
      ),
    );
  }

  Future<bool> updateCategory(UpdateCategoryDaoParams params) async {
    final updatedRows =
        await (update(
          categories,
        )..where((table) => table.id.equals(params.id))).write(
          CategoriesCompanion(
            code: Value(params.code),
            name: Value(params.name),
            isActive: Value(params.isActive),
          ),
        );
    return updatedRows > 0;
  }

  Future<List<ProductData>> getProducts({
    bool onlyActive = false,
    int? categoryId,
  }) {
    final query = select(products)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);
    if (onlyActive) {
      query.where((table) => table.isActive.equals(true));
    }
    if (categoryId != null) {
      query.where((table) => table.categoryId.equals(categoryId));
    }
    return query.get();
  }

  Future<ProductData?> getProductById(int id) {
    return (select(
      products,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<List<String>> getProductSkus() async {
    final rows = await select(products).get();
    return rows.map((row) => row.sku).toList(growable: false);
  }

  Future<List<ProductPackageData>> getAllProductPackages() {
    return (select(
      productPackages,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
  }

  Future<List<ProductPackageData>> getProductPackages(int productId) {
    return (select(productPackages)
          ..where((table) => table.productId.equals(productId))
          ..orderBy([(table) => OrderingTerm.asc(table.id)]))
        .get();
  }

  Future<ProductData> insertProduct(CreateProductDaoParams params) {
    return transaction(() async {
      final firstPkg = params.packages.isNotEmpty
          ? params.packages.first
          : null;
      final resolvedSku = params.sku.trim().isNotEmpty
          ? ProductSkuGenerator.normalize(params.sku)
          : ProductSkuGenerator.nextIncrementalSku(
              productName: params.name,
              existingSkus: await getProductSkus(),
            );
      final created = await into(products).insertReturning(
        ProductsCompanion.insert(
          categoryId: params.categoryId,
          sku: resolvedSku,
          name: params.name,
          baseUnit: params.baseUnit,
          allowDecimals: Value(params.allowDecimals),
          packageName: Value(firstPkg?.name ?? params.packageName),
          quantityPerPackageThousandths: Value(
            firstPkg?.quantityPerPackageThousandths ??
                params.quantityPerPackageThousandths,
          ),
          salePriceCents: Value(params.salePriceCents),
          isActive: Value(params.isActive),
        ),
      );
      await _replaceProductPackages(created.id, params.packages);
      return created;
    });
  }

  Future<bool> updateProduct(UpdateProductDaoParams params) {
    return transaction(() async {
      final firstPkg = params.packages.isNotEmpty
          ? params.packages.first
          : null;
      final updatedRows =
          await (update(
            products,
          )..where((table) => table.id.equals(params.id))).write(
            ProductsCompanion(
              categoryId: Value(params.categoryId),
              sku: Value(params.sku),
              name: Value(params.name),
              baseUnit: Value(params.baseUnit),
              allowDecimals: Value(params.allowDecimals),
              packageName: Value(firstPkg?.name ?? params.packageName),
              quantityPerPackageThousandths: Value(
                firstPkg?.quantityPerPackageThousandths ??
                    params.quantityPerPackageThousandths,
              ),
              salePriceCents: Value(params.salePriceCents),
              isActive: Value(params.isActive),
            ),
          );
      if (updatedRows > 0) {
        await _replaceProductPackages(params.id, params.packages);
      }
      return updatedRows > 0;
    });
  }

  Future<void> _replaceProductPackages(
    int productId,
    List<ProductPackageDaoItem> items,
  ) async {
    await (delete(
      productPackages,
    )..where((table) => table.productId.equals(productId))).go();
    for (final item in items) {
      await into(productPackages).insert(
        ProductPackagesCompanion.insert(
          productId: productId,
          name: item.name,
          quantityPerPackageThousandths: item.quantityPerPackageThousandths,
        ),
      );
    }
  }

  Future<List<PersonData>> getPeople({bool onlyActive = false}) {
    final query = select(people)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);
    if (onlyActive) {
      query.where((table) => table.isActive.equals(true));
    }
    return query.get();
  }

  Future<PersonData?> getPersonById(int id) {
    return (select(
      people,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<PersonData> insertPerson(CreatePersonDaoParams params) {
    return into(people).insertReturning(
      PeopleCompanion.insert(
        name: params.name,
        alias: Value(params.alias),
        canAttend: Value(params.canAttend),
        isActive: Value(params.isActive),
      ),
    );
  }

  Future<bool> updatePerson(UpdatePersonDaoParams params) async {
    final updatedRows =
        await (update(
          people,
        )..where((table) => table.id.equals(params.id))).write(
          PeopleCompanion(
            name: Value(params.name),
            alias: Value(params.alias),
            canAttend: Value(params.canAttend),
            isActive: Value(params.isActive),
          ),
        );
    return updatedRows > 0;
  }
}
