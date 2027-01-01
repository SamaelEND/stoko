import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../entities/category.dart';
import '../entities/person.dart';
import '../entities/product.dart';
import '../entities/product_package.dart';

final class CreateCategoryParams extends Equatable {
  const CreateCategoryParams({
    required this.name,
    this.code,
    this.isActive = true,
  });

  final String name;
  final String? code;
  final bool isActive;

  @override
  List<Object?> get props => [name, code, isActive];
}

final class UpdateCategoryParams extends Equatable {
  const UpdateCategoryParams({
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

final class CreateProductParams extends Equatable {
  const CreateProductParams({
    required this.categoryId,
    this.sku,
    required this.name,
    required this.baseUnit,
    this.allowDecimals = false,
    this.packageName,
    this.quantityPerPackage,
    this.salePrice,
    this.packages = const [],
    this.isActive = true,
  });

  final int categoryId;
  final String? sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final String? packageName;
  final Quantity? quantityPerPackage;
  final Money? salePrice;
  final List<ProductPackage> packages;
  final bool isActive;

  @override
  List<Object?> get props => [
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
    packageName,
    quantityPerPackage,
    salePrice,
    packages,
    isActive,
  ];
}

final class UpdateProductParams extends Equatable {
  const UpdateProductParams({
    required this.id,
    required this.categoryId,
    this.sku = '',
    required this.name,
    required this.baseUnit,
    required this.allowDecimals,
    this.packageName,
    this.quantityPerPackage,
    this.salePrice,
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
  final Quantity? quantityPerPackage;
  final Money? salePrice;
  final List<ProductPackage> packages;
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
    quantityPerPackage,
    salePrice,
    packages,
    isActive,
  ];
}

final class CreatePersonParams extends Equatable {
  const CreatePersonParams({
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

final class UpdatePersonParams extends Equatable {
  const UpdatePersonParams({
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

/// Contrato de repositorio puro del dominio para categorías, productos y personal.
abstract interface class CatalogsRepository {
  Future<Result<List<Category>>> getCategories({bool onlyActive = false});
  Future<Result<List<String>>> getAllCategoryCodes();
  Future<Result<Category>> createCategory(CreateCategoryParams params);
  Future<Result<Category>> updateCategory(UpdateCategoryParams params);

  Future<Result<List<Product>>> getProducts({
    bool onlyActive = false,
    int? categoryId,
  });
  Future<Result<List<String>>> getAllProductSkus();
  Future<Result<Product>> createProduct(CreateProductParams params);
  Future<Result<Product>> updateProduct(UpdateProductParams params);

  /// Última categoría elegida al crear un producto, usada como valor por defecto.
  Future<int?> getLastSelectedProductCategoryId();
  Future<void> setLastSelectedProductCategoryId(int categoryId);

  Future<Result<List<Person>>> getPeople({bool onlyActive = false});
  Future<Result<Person>> createPerson(CreatePersonParams params);
  Future<Result<Person>> updatePerson(UpdatePersonParams params);
}
