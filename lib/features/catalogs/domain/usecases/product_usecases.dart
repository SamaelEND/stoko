import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../../core/value_objects/money.dart';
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
    int? categoryId,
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

  Future<int?> call() => _repository.getLastSelectedProductCategoryId();
}

class SetLastSelectedProductCategoryUseCase {
  const SetLastSelectedProductCategoryUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<void> call(int categoryId) =>
      _repository.setLastSelectedProductCategoryId(categoryId);
}

class CreateProductUseCase {
  const CreateProductUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Product>> call(CreateProductParams params) async {
    final normalizedPackages = _resolvePackages(
      packages: params.packages,
      packageName: params.packageName,
      quantityPerPackage: params.quantityPerPackage,
    );
    final validation = _validateProduct(
      categoryId: params.categoryId,
      name: params.name,
      baseUnit: params.baseUnit,
      allowDecimals: params.allowDecimals,
      packageName: params.packageName,
      quantityPerPackage: params.quantityPerPackage,
      salePrice: params.salePrice,
      packages: normalizedPackages,
    );
    if (validation != null) {
      return FailureResult(validation);
    }

    final firstPkg = normalizedPackages.isEmpty
        ? null
        : normalizedPackages.first;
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
        packageName: firstPkg?.name,
        quantityPerPackage: firstPkg?.quantityPerPackage,
        salePrice: params.salePrice,
        packages: normalizedPackages,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdateProductUseCase {
  const UpdateProductUseCase(this._repository);

  final CatalogsRepository _repository;

  Future<Result<Product>> call(UpdateProductParams params) async {
    final normalizedPackages = _resolvePackages(
      packages: params.packages,
      packageName: params.packageName,
      quantityPerPackage: params.quantityPerPackage,
    );
    final validation = _validateProduct(
      categoryId: params.categoryId,
      name: params.name,
      baseUnit: params.baseUnit,
      allowDecimals: params.allowDecimals,
      packageName: params.packageName,
      quantityPerPackage: params.quantityPerPackage,
      salePrice: params.salePrice,
      packages: normalizedPackages,
    );
    if (validation != null) {
      return FailureResult(validation);
    }

    final firstPkg = normalizedPackages.isEmpty
        ? null
        : normalizedPackages.first;
    final normalizedSku = ProductSkuGenerator.normalize(params.sku);
    return _repository.updateProduct(
      UpdateProductParams(
        id: params.id,
        categoryId: params.categoryId,
        sku: normalizedSku,
        name: TextNormalizer.toTitleCase(params.name),
        baseUnit: params.baseUnit.trim(),
        allowDecimals: params.allowDecimals,
        packageName: firstPkg?.name,
        quantityPerPackage: firstPkg?.quantityPerPackage,
        salePrice: params.salePrice,
        packages: normalizedPackages,
        isActive: params.isActive,
      ),
    );
  }
}

String? _normalizeOptional(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

List<ProductPackage> _resolvePackages({
  required List<ProductPackage> packages,
  required String? packageName,
  required Quantity? quantityPerPackage,
}) {
  if (packages.isNotEmpty) {
    return packages
        .map(
          (p) => ProductPackage(
            id: p.id,
            productId: p.productId,
            name: TextNormalizer.toTitleCase(p.name),
            quantityPerPackage: p.quantityPerPackage,
          ),
        )
        .toList(growable: false);
  }
  final normalizedName = TextNormalizer.toTitleCaseOrNull(packageName);
  if (normalizedName != null && quantityPerPackage != null) {
    return [
      ProductPackage(
        name: normalizedName,
        quantityPerPackage: quantityPerPackage,
      ),
    ];
  }
  return const [];
}

ValidationFailure? _validateProduct({
  required int categoryId,
  required String name,
  required String baseUnit,
  required bool allowDecimals,
  required String? packageName,
  required Quantity? quantityPerPackage,
  required Money? salePrice,
  required List<ProductPackage> packages,
}) {
  if (categoryId <= 0) {
    return const ValidationFailure('Selecciona una categoría válida.');
  }
  if (name.trim().isEmpty) {
    return const ValidationFailure('El nombre del producto es obligatorio.');
  }
  if (baseUnit.trim().isEmpty) {
    return const ValidationFailure('La unidad base es obligatoria.');
  }
  if (salePrice != null && salePrice.isNegative) {
    return const ValidationFailure('El precio de venta no puede ser negativo.');
  }

  // Compatibilidad: si no pasó lista `packages`, valida que no venga empaque incompleto.
  if (packages.isEmpty) {
    final hasLegacyName = _normalizeOptional(packageName) != null;
    final hasLegacyQty = quantityPerPackage != null;
    if (hasLegacyName != hasLegacyQty) {
      return const ValidationFailure(
        'Completa tanto el nombre del empaque como la cantidad por empaque.',
      );
    }
  }

  for (final pkg in packages) {
    if (pkg.name.trim().isEmpty) {
      return const ValidationFailure(
        'Cada presentación debe tener un nombre (ej. Caja, Paquete).',
      );
    }
    if (!pkg.quantityPerPackage.isPositive) {
      return const ValidationFailure(
        'La cantidad por empaque debe ser mayor a cero.',
      );
    }
    if (!allowDecimals && !pkg.quantityPerPackage.value.isInteger) {
      return const ValidationFailure(
        'Si el producto no permite decimales, el empaque debe ser un número entero.',
      );
    }
  }
  return null;
}
