import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../../core/value_objects/quantity.dart';
import '../entities/product.dart';
import '../entities/product_package.dart';
import '../repositories/catalogs_repository.dart';
import '../utils/product_sku_generator.dart';

class GetProductsUseCase {
  const GetProductsUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<List<Product>>> call({
    bool onlyActive = false,
    String? categoryId,
  }) {
    return _repository.getProducts(
      onlyActive: onlyActive,
      categoryId: categoryId,
    );
  }
}

class GetProductSkusUseCase {
  const GetProductSkusUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<List<String>>> call() => _repository.getAllProductSkus();
}

class GetLastSelectedProductCategoryUseCase {
  const GetLastSelectedProductCategoryUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<String?> call() => _repository.getLastSelectedProductCategoryId();
}

class SetLastSelectedProductCategoryUseCase {
  const SetLastSelectedProductCategoryUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<void> call(String categoryId) =>
      _repository.setLastSelectedProductCategoryId(categoryId);
}

class CreateProductUseCase {
  const CreateProductUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Product>> call(CreateProductParams params) async {
    final validation = _validateProduct(
      categoryId: params.categoryId,
      name: params.name,
      baseUnit: params.baseUnit,
    );
    if (validation != null) {
      return FailureResult(validation);
    }

    final normalizedSku = _normalizeOptional(params.sku);
    return _repository.createProduct(
      CreateProductParams(
        categoryId: params.categoryId,
        sku: normalizedSku == null
            ? null
            : ProductSkuGenerator.normalize(normalizedSku),
        name: TextNormalizer.toTitleCase(params.name),
        baseUnit: params.baseUnit.trim(),
        allowDecimals: params.allowDecimals,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdateProductUseCase {
  const UpdateProductUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Product>> call(UpdateProductParams params) async {
    final validation = _validateProduct(
      categoryId: params.categoryId,
      name: params.name,
      baseUnit: params.baseUnit,
    );
    if (validation != null) {
      return FailureResult(validation);
    }

    final normalizedSku = ProductSkuGenerator.normalize(params.sku);
    if (normalizedSku.isEmpty) {
      return const FailureResult(
        ValidationFailure('El SKU del producto es obligatorio.'),
      );
    }
    return _repository.updateProduct(
      UpdateProductParams(
        id: params.id,
        categoryId: params.categoryId,
        sku: normalizedSku,
        name: TextNormalizer.toTitleCase(params.name),
        baseUnit: params.baseUnit.trim(),
        allowDecimals: params.allowDecimals,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdateProductSalePriceUseCase {
  const UpdateProductSalePriceUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Product>> call(UpdateProductSalePriceParams params) async {
    if (params.salePrice != null && params.salePrice!.isNegative) {
      return const FailureResult(
        ValidationFailure('El precio de venta no puede ser negativo.'),
      );
    }
    return _repository.updateProductSalePrice(params);
  }
}

class UpdateProductPackagesUseCase {
  const UpdateProductPackagesUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Product>> call(UpdateProductPackagesParams params) async {
    if (params.productId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona un producto válido.'),
      );
    }

    final seenKeys = <(String, Quantity)>{};
    final normalizedPackages = <ProductPackage>[];
    for (final pkg in params.packages) {
      if (pkg.packageId.trim().isEmpty) {
        return const FailureResult(
          ValidationFailure('Selecciona una presentación válida.'),
        );
      }
      if (!pkg.quantityPerPackage.isPositive) {
        return const FailureResult(
          ValidationFailure(
            'La cantidad por presentación debe ser mayor a cero.',
          ),
        );
      }
      if (!params.allowDecimals && !pkg.quantityPerPackage.value.isInteger) {
        return const FailureResult(
          ValidationFailure(
            'Si el producto no permite decimales, la presentación debe ser un número entero.',
          ),
        );
      }
      if (!seenKeys.add((pkg.packageId, pkg.quantityPerPackage))) {
        return const FailureResult(
          ValidationFailure(
            'No puedes repetir la misma presentación con la misma cantidad.',
          ),
        );
      }
      normalizedPackages.add(
        ProductPackage(
          productId: params.productId,
          packageId: pkg.packageId,
          name: pkg.name.trim(),
          quantityPerPackage: pkg.quantityPerPackage,
        ),
      );
    }

    return _repository.updateProductPackages(
      UpdateProductPackagesParams(
        productId: params.productId,
        allowDecimals: params.allowDecimals,
        packages: normalizedPackages,
      ),
    );
  }
}

String? _normalizeOptional(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

ValidationFailure? _validateProduct({
  required String categoryId,
  required String name,
  required String baseUnit,
}) {
  if (categoryId.trim().isEmpty) {
    return const ValidationFailure('Selecciona una categoría válida.');
  }
  if (name.trim().isEmpty) {
    return const ValidationFailure('El nombre del producto es obligatorio.');
  }
  if (baseUnit.trim().isEmpty) {
    return const ValidationFailure('La unidad base es obligatoria.');
  }
  return null;
}
