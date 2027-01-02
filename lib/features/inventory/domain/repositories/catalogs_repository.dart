import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../entities/category.dart';
import '../entities/package.dart';
import '../../../people/domain/entities/person.dart';
import '../entities/product.dart';
import '../entities/product_package.dart';

final class CreateCategoryParams extends Equatable {
  const CreateCategoryParams({
    required this.name,
    this.code,
    this.description,
    this.isActive = true,
  });

  final String name;
  final String? code;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [name, code, description, isActive];
}

final class UpdateCategoryParams extends Equatable {
  const UpdateCategoryParams({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.isActive,
  });

  final String id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [id, code, name, description, isActive];
}

final class CreatePackageParams extends Equatable {
  const CreatePackageParams({
    required this.name,
    this.description,
    this.isActive = true,
  });

  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [name, description, isActive];
}

final class UpdatePackageParams extends Equatable {
  const UpdatePackageParams({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });

  final String id;
  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, description, isActive];
}

final class CreateProductParams extends Equatable {
  const CreateProductParams({
    required this.categoryId,
    this.sku,
    required this.name,
    required this.baseUnit,
    this.allowDecimals = false,
    this.isActive = true,
  });

  final String categoryId;
  final String? sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final bool isActive;

  @override
  List<Object?> get props => [
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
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
    required this.isActive,
  });

  final String id;
  final String categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
    isActive,
  ];
}

final class UpdateProductSalePriceParams extends Equatable {
  const UpdateProductSalePriceParams({required this.id, this.salePrice});

  final String id;
  final Money? salePrice;

  @override
  List<Object?> get props => [id, salePrice];
}

final class UpdateProductPackagesParams extends Equatable {
  const UpdateProductPackagesParams({
    required this.productId,
    required this.allowDecimals,
    required this.packages,
  });

  final String productId;
  final bool allowDecimals;
  final List<ProductPackage> packages;

  @override
  List<Object?> get props => [productId, allowDecimals, packages];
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

  final String id;
  final String name;
  final String? alias;
  final bool canAttend;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, alias, canAttend, isActive];
}

/// Contrato de repositorio puro del dominio para categorías, productos,
/// presentaciones y personal.
abstract interface class CatalogsRepository {
  Future<Result<List<Category>>> getCategories({bool onlyActive = false});
  Future<Result<List<String>>> getAllCategoryCodes();
  Future<Result<Category>> createCategory(CreateCategoryParams params);
  Future<Result<Category>> updateCategory(UpdateCategoryParams params);

  Future<Result<List<Package>>> getPackages({bool onlyActive = false});
  Future<Result<Package>> createPackage(CreatePackageParams params);
  Future<Result<Package>> updatePackage(UpdatePackageParams params);

  Future<Result<List<Product>>> getProducts({
    bool onlyActive = false,
    String? categoryId,
  });
  Future<Result<List<String>>> getAllProductSkus();
  Future<Result<Product>> createProduct(CreateProductParams params);
  Future<Result<Product>> updateProduct(UpdateProductParams params);
  Future<Result<Product>> updateProductSalePrice(
    UpdateProductSalePriceParams params,
  );
  Future<Result<Product>> updateProductPackages(
    UpdateProductPackagesParams params,
  );

  /// Última categoría elegida al crear un producto, usada como valor por defecto.
  Future<String?> getLastSelectedProductCategoryId();
  Future<void> setLastSelectedProductCategoryId(String categoryId);

  Future<Result<List<Person>>> getPeople({bool onlyActive = false});
  Future<Result<Person>> createPerson(CreatePersonParams params);
  Future<Result<Person>> updatePerson(UpdatePersonParams params);
}
