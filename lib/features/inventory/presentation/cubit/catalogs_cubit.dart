import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/package.dart';
import '../../../people/domain/entities/person.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/variant_attribute.dart';
import '../../domain/repositories/catalogs_repository.dart';
import '../../domain/repositories/variants_repository.dart';
import '../../domain/usecases/category_usecases.dart';
import '../../domain/usecases/package_usecases.dart';
import '../../../people/domain/usecases/person_usecases.dart';
import '../../domain/usecases/product_usecases.dart';
import '../../domain/usecases/variant_usecases.dart';
import 'catalogs_state.dart';

/// Cubit que coordina los catálogos globales: categorías, presentaciones,
/// productos y personal.
class CatalogsCubit extends Cubit<CatalogsState> {
  CatalogsCubit({
    required this._getCategories,
    this._getCategoryCodes,
    required this._createCategory,
    required this._updateCategory,
    required this._getPackages,
    required this._createPackage,
    required this._updatePackage,
    required this._getProducts,
    this._getProductSkus,
    this._getLastSelectedProductCategory,
    this._setLastSelectedProductCategory,
    required this._createProduct,
    required this._updateProduct,
    required this._updateProductSalePrice,
    required this._updateProductPackages,
    required this._getPeople,
    required this._createPerson,
    required this._updatePerson,
    this._getVariantAttributes,
    this._createVariantAttribute,
    this._updateVariantAttribute,
    this._createVariantAttributeValue,
    this._getVariantAttributeValueUsage,
    this._updateVariantAttributeValue,
    this._getVariantSkus,
    this._saveProductVariants,
    this._setProductTrackStockByVariant,
  }) : super(const CatalogsState());

  final GetCategoriesUseCase _getCategories;
  final GetCategoryCodesUseCase? _getCategoryCodes;
  final CreateCategoryUseCase _createCategory;
  final UpdateCategoryUseCase _updateCategory;
  final GetPackagesUseCase _getPackages;
  final CreatePackageUseCase _createPackage;
  final UpdatePackageUseCase _updatePackage;
  final GetProductsUseCase _getProducts;
  final GetProductSkusUseCase? _getProductSkus;
  final GetLastSelectedProductCategoryUseCase? _getLastSelectedProductCategory;
  final SetLastSelectedProductCategoryUseCase? _setLastSelectedProductCategory;
  final CreateProductUseCase _createProduct;
  final UpdateProductUseCase _updateProduct;
  final UpdateProductSalePriceUseCase _updateProductSalePrice;
  final UpdateProductPackagesUseCase _updateProductPackages;
  final GetPeopleUseCase _getPeople;
  final CreatePersonUseCase _createPerson;
  final UpdatePersonUseCase _updatePerson;
  final GetVariantAttributesUseCase? _getVariantAttributes;
  final CreateVariantAttributeUseCase? _createVariantAttribute;
  final UpdateVariantAttributeUseCase? _updateVariantAttribute;
  final CreateVariantAttributeValueUseCase? _createVariantAttributeValue;
  final GetVariantAttributeValueUsageUseCase? _getVariantAttributeValueUsage;
  final UpdateVariantAttributeValueUseCase? _updateVariantAttributeValue;
  final GetVariantSkusUseCase? _getVariantSkus;
  final SaveProductVariantsUseCase? _saveProductVariants;
  final SetProductTrackStockByVariantUseCase? _setProductTrackStockByVariant;

  Future<void> loadAll() async {
    emit(state.copyWith(status: CatalogsStatus.loading, clearError: true));
    try {
      final (
        categoriesResult,
        packagesResult,
        productsResult,
        peopleResult,
      ) = await (
        _getCategories(),
        _getPackages(),
        _getProducts(),
        _getPeople(),
      ).wait;
      if (isClosed) return;

      for (final result in [
        categoriesResult,
        packagesResult,
        productsResult,
        peopleResult,
      ]) {
        if (result case FailureResult(:final failure)) {
          emit(
            state.copyWith(
              status: CatalogsStatus.failure,
              errorMessage: failure.message,
            ),
          );
          return;
        }
      }

      final lastCategoryId =
          await _getLastSelectedProductCategory?.call() ??
          state.lastSelectedProductCategoryId;
      final variantsResult = _getVariantAttributes == null
          ? null
          : await _getVariantAttributes();
      if (isClosed) return;
      if (variantsResult case FailureResult(:final failure)) {
        emit(
          state.copyWith(
            status: CatalogsStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: CatalogsStatus.loaded,
          categories: (categoriesResult as Success<List<Category>>).value,
          packages: (packagesResult as Success<List<Package>>).value,
          variantAttributes: variantsResult is Success<List<VariantAttribute>>
              ? variantsResult.value
              : state.variantAttributes,
          products: (productsResult as Success<List<Product>>).value,
          people: (peopleResult as Success<List<Person>>).value,
          lastSelectedProductCategoryId: lastCategoryId,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: CatalogsStatus.failure,
          errorMessage: 'No se pudo cargar el catálogo: $error',
        ),
      );
    }
  }

  /// Consulta en BD los códigos actuales de categorías para sugerir el siguiente incremental.
  Future<List<String>> loadCategoryCodes() async {
    if (_getCategoryCodes != null) {
      final result = await _getCategoryCodes();
      if (result case Success(:final value)) {
        return value;
      }
    }
    return state.categories.map((c) => c.code).toList(growable: false);
  }

  /// Consulta en BD los SKUs actuales de productos para sugerir el siguiente incremental.
  Future<List<String>> loadProductSkus() async {
    if (_getProductSkus != null) {
      final result = await _getProductSkus();
      if (result case Success(:final value)) {
        return value;
      }
    }
    return state.products.map((p) => p.sku).toList(growable: false);
  }

  /// Recuerda la última categoría elegida al crear productos para preseleccionarla.
  Future<void> rememberProductCategory(String categoryId) async {
    if (state.lastSelectedProductCategoryId != categoryId) {
      emit(state.copyWith(lastSelectedProductCategoryId: categoryId));
    }
    await _setLastSelectedProductCategory?.call(categoryId);
  }

  /// Devuelve `null` si se guardó correctamente o el mensaje de error si falló.
  Future<String?> createCategory(CreateCategoryParams params) {
    return _submitAndReload(() => _createCategory(params));
  }

  Future<String?> updateCategory(UpdateCategoryParams params) {
    return _submitAndReload(() => _updateCategory(params));
  }

  Future<String?> toggleCategoryActive(Category category) {
    return updateCategory(
      UpdateCategoryParams(
        id: category.id,
        code: category.code,
        name: category.name,
        description: category.description,
        isActive: !category.isActive,
      ),
    );
  }

  Future<String?> createPackage(CreatePackageParams params) {
    return _submitAndReload(() => _createPackage(params));
  }

  Future<String?> updatePackage(UpdatePackageParams params) {
    return _submitAndReload(() => _updatePackage(params));
  }

  Future<String?> togglePackageActive(Package package) {
    return updatePackage(
      UpdatePackageParams(
        id: package.id,
        name: package.name,
        description: package.description,
        isActive: !package.isActive,
      ),
    );
  }

  Future<String?> createProduct(CreateProductParams params) {
    return _submitAndReload(() => _createProduct(params));
  }

  Future<String?> updateProduct(UpdateProductParams params) {
    return _submitAndReload(() => _updateProduct(params));
  }

  Future<String?> updateProductSalePrice(UpdateProductSalePriceParams params) {
    return _submitAndReload(() => _updateProductSalePrice(params));
  }

  Future<String?> updateProductPackages(UpdateProductPackagesParams params) {
    return _submitAndReload(() => _updateProductPackages(params));
  }

  Future<String?> toggleProductActive(Product product) {
    return updateProduct(
      UpdateProductParams(
        id: product.id,
        categoryId: product.categoryId,
        sku: product.sku,
        name: product.name,
        baseUnit: product.baseUnit,
        allowDecimals: product.allowDecimals,
        isActive: !product.isActive,
      ),
    );
  }

  Future<String?> createPerson(CreatePersonParams params) {
    return _submitAndReload(() => _createPerson(params));
  }

  Future<String?> updatePerson(UpdatePersonParams params) {
    return _submitAndReload(() => _updatePerson(params));
  }

  Future<String?> togglePersonActive(Person person) {
    return updatePerson(
      UpdatePersonParams(
        id: person.id,
        name: person.name,
        alias: person.alias,
        canAttend: person.canAttend,
        isActive: !person.isActive,
      ),
    );
  }

  Future<List<String>> loadVariantSkus() async {
    if (_getVariantSkus != null) {
      final result = await _getVariantSkus();
      if (result case Success(:final value)) return value;
    }
    return state.products
        .expand((p) => p.variants)
        .map((v) => v.sku)
        .toList(growable: false);
  }

  Future<String?> createVariantAttribute(CreateVariantAttributeParams params) {
    final useCase = _createVariantAttribute;
    if (useCase == null) {
      return Future.value('Módulo de variantes no disponible.');
    }
    return _submitAndReload(() => useCase(params));
  }

  Future<String?> updateVariantAttribute(UpdateVariantAttributeParams params) {
    final useCase = _updateVariantAttribute;
    if (useCase == null) {
      return Future.value('Módulo de variantes no disponible.');
    }
    return _submitAndReload(() => useCase(params));
  }

  Future<String?> toggleVariantAttributeActive(VariantAttribute attribute) {
    return updateVariantAttribute(
      UpdateVariantAttributeParams(
        id: attribute.id,
        name: attribute.name,
        description: attribute.description,
        isActive: !attribute.isActive,
      ),
    );
  }

  Future<String?> createVariantAttributeValue(
    CreateVariantAttributeValueParams params,
  ) {
    final useCase = _createVariantAttributeValue;
    if (useCase == null) {
      return Future.value('Módulo de variantes no disponible.');
    }
    return _submitAndReload(() => useCase(params));
  }

  Future<({int variantCount, int productCount})> getVariantAttributeValueUsage(
    String valueId,
  ) async {
    final useCase = _getVariantAttributeValueUsage;
    if (useCase == null) return (variantCount: 0, productCount: 0);
    final result = await useCase(valueId);
    if (result case Success(:final value)) return value;
    return (variantCount: 0, productCount: 0);
  }

  Future<String?> updateVariantAttributeValue(
    UpdateVariantAttributeValueParams params,
  ) {
    final useCase = _updateVariantAttributeValue;
    if (useCase == null) {
      return Future.value('Módulo de variantes no disponible.');
    }
    return _submitAndReload(() => useCase(params));
  }

  Future<String?> toggleVariantAttributeValueActive(
    VariantAttributeValue value,
  ) {
    return updateVariantAttributeValue(
      UpdateVariantAttributeValueParams(
        id: value.id,
        name: value.name,
        isActive: !value.isActive,
      ),
    );
  }

  Future<String?> saveProductVariants(SaveProductVariantsParams params) {
    final useCase = _saveProductVariants;
    if (useCase == null) {
      return Future.value('Módulo de variantes no disponible.');
    }
    return _submitAndReload(() => useCase(params));
  }

  Future<String?> setProductTrackStockByVariant({
    required String productId,
    required bool enabled,
  }) {
    final useCase = _setProductTrackStockByVariant;
    if (useCase == null) {
      return Future.value('Módulo de variantes no disponible.');
    }
    return _submitAndReload(
      () => useCase(productId: productId, enabled: enabled),
    );
  }

  /// Ejecuta una mutación bloqueando envíos concurrentes y recargando sin perder el listado actual si falla.
  Future<String?> _submitAndReload<T>(
    Future<Result<T>> Function() action,
  ) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await action();
    if (isClosed) {
      return switch (result) {
        FailureResult(:final failure) => failure.message,
        Success() => null,
      };
    }
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success():
        final (
          categoriesResult,
          packagesResult,
          productsResult,
          peopleResult,
        ) = await (
          _getCategories(),
          _getPackages(),
          _getProducts(),
          _getPeople(),
        ).wait;
        final variantsResult = _getVariantAttributes == null
            ? null
            : await _getVariantAttributes();
        if (isClosed) return null;

        emit(
          state.copyWith(
            status: CatalogsStatus.loaded,
            isSubmitting: false,
            categories: categoriesResult is Success<List<Category>>
                ? categoriesResult.value
                : state.categories,
            packages: packagesResult is Success<List<Package>>
                ? packagesResult.value
                : state.packages,
            variantAttributes: variantsResult is Success<List<VariantAttribute>>
                ? variantsResult.value
                : state.variantAttributes,
            products: productsResult is Success<List<Product>>
                ? productsResult.value
                : state.products,
            people: peopleResult is Success<List<Person>>
                ? peopleResult.value
                : state.people,
          ),
        );
        return null;
    }
  }
}
