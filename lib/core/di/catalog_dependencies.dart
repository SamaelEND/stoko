import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/inventory/data/repositories/catalogs_repository_impl.dart';
import '../../features/inventory/data/repositories/variants_repository_impl.dart';
import '../../features/inventory/domain/repositories/catalogs_repository.dart';
import '../../features/inventory/domain/repositories/variants_repository.dart';
import '../../features/inventory/domain/usecases/category_usecases.dart';
import '../../features/inventory/domain/usecases/package_usecases.dart';
import '../../features/people/domain/usecases/person_usecases.dart';
import '../../features/inventory/domain/usecases/product_usecases.dart';
import '../../features/inventory/domain/usecases/variant_usecases.dart';
import '../../features/inventory/presentation/cubit/catalogs_cubit.dart';
import '../database/daos/catalogs_dao.dart';
import '../database/daos/variants_dao.dart';

/// Registra repositorio, casos de uso y Cubit del módulo de catálogos.
void registerCatalogDependencies(GetIt getIt, SharedPreferences? preferences) {
  if (!getIt.isRegistered<CatalogsRepository>()) {
    getIt.registerLazySingleton<CatalogsRepository>(
      () => CatalogsRepositoryImpl(
        getIt<CatalogsDao>(),
        preferences: preferences,
      ),
    );
  }
  if (!getIt.isRegistered<GetCategoriesUseCase>()) {
    getIt.registerLazySingleton<GetCategoriesUseCase>(
      () => GetCategoriesUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetCategoryCodesUseCase>()) {
    getIt.registerLazySingleton<GetCategoryCodesUseCase>(
      () => GetCategoryCodesUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateCategoryUseCase>()) {
    getIt.registerLazySingleton<CreateCategoryUseCase>(
      () => CreateCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateCategoryUseCase>()) {
    getIt.registerLazySingleton<UpdateCategoryUseCase>(
      () => UpdateCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetPackagesUseCase>()) {
    getIt.registerLazySingleton<GetPackagesUseCase>(
      () => GetPackagesUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreatePackageUseCase>()) {
    getIt.registerLazySingleton<CreatePackageUseCase>(
      () => CreatePackageUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdatePackageUseCase>()) {
    getIt.registerLazySingleton<UpdatePackageUseCase>(
      () => UpdatePackageUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetProductsUseCase>()) {
    getIt.registerLazySingleton<GetProductsUseCase>(
      () => GetProductsUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetProductSkusUseCase>()) {
    getIt.registerLazySingleton<GetProductSkusUseCase>(
      () => GetProductSkusUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetLastSelectedProductCategoryUseCase>()) {
    getIt.registerLazySingleton<GetLastSelectedProductCategoryUseCase>(
      () => GetLastSelectedProductCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<SetLastSelectedProductCategoryUseCase>()) {
    getIt.registerLazySingleton<SetLastSelectedProductCategoryUseCase>(
      () => SetLastSelectedProductCategoryUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateProductUseCase>()) {
    getIt.registerLazySingleton<CreateProductUseCase>(
      () => CreateProductUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateProductUseCase>()) {
    getIt.registerLazySingleton<UpdateProductUseCase>(
      () => UpdateProductUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateProductSalePriceUseCase>()) {
    getIt.registerLazySingleton<UpdateProductSalePriceUseCase>(
      () => UpdateProductSalePriceUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateProductPackagesUseCase>()) {
    getIt.registerLazySingleton<UpdateProductPackagesUseCase>(
      () => UpdateProductPackagesUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetPeopleUseCase>()) {
    getIt.registerLazySingleton<GetPeopleUseCase>(
      () => GetPeopleUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreatePersonUseCase>()) {
    getIt.registerLazySingleton<CreatePersonUseCase>(
      () => CreatePersonUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdatePersonUseCase>()) {
    getIt.registerLazySingleton<UpdatePersonUseCase>(
      () => UpdatePersonUseCase(getIt<CatalogsRepository>()),
    );
  }
  if (!getIt.isRegistered<VariantsRepository>()) {
    getIt.registerLazySingleton<VariantsRepository>(
      () => VariantsRepositoryImpl(getIt<VariantsDao>()),
    );
  }
  if (!getIt.isRegistered<GetVariantAttributesUseCase>()) {
    getIt.registerLazySingleton<GetVariantAttributesUseCase>(
      () => GetVariantAttributesUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateVariantAttributeUseCase>()) {
    getIt.registerLazySingleton<CreateVariantAttributeUseCase>(
      () => CreateVariantAttributeUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateVariantAttributeUseCase>()) {
    getIt.registerLazySingleton<UpdateVariantAttributeUseCase>(
      () => UpdateVariantAttributeUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<CreateVariantAttributeValueUseCase>()) {
    getIt.registerLazySingleton<CreateVariantAttributeValueUseCase>(
      () => CreateVariantAttributeValueUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetVariantAttributeValueUsageUseCase>()) {
    getIt.registerLazySingleton<GetVariantAttributeValueUsageUseCase>(
      () => GetVariantAttributeValueUsageUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<UpdateVariantAttributeValueUseCase>()) {
    getIt.registerLazySingleton<UpdateVariantAttributeValueUseCase>(
      () => UpdateVariantAttributeValueUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<GetVariantSkusUseCase>()) {
    getIt.registerLazySingleton<GetVariantSkusUseCase>(
      () => GetVariantSkusUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<SaveProductVariantsUseCase>()) {
    getIt.registerLazySingleton<SaveProductVariantsUseCase>(
      () => SaveProductVariantsUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<SetProductTrackStockByVariantUseCase>()) {
    getIt.registerLazySingleton<SetProductTrackStockByVariantUseCase>(
      () => SetProductTrackStockByVariantUseCase(getIt<VariantsRepository>()),
    );
  }
  if (!getIt.isRegistered<CatalogsCubit>()) {
    getIt.registerFactory<CatalogsCubit>(
      () => CatalogsCubit(
        getCategories: getIt<GetCategoriesUseCase>(),
        getCategoryCodes: getIt<GetCategoryCodesUseCase>(),
        createCategory: getIt<CreateCategoryUseCase>(),
        updateCategory: getIt<UpdateCategoryUseCase>(),
        getPackages: getIt<GetPackagesUseCase>(),
        createPackage: getIt<CreatePackageUseCase>(),
        updatePackage: getIt<UpdatePackageUseCase>(),
        getProducts: getIt<GetProductsUseCase>(),
        getProductSkus: getIt<GetProductSkusUseCase>(),
        getLastSelectedProductCategory:
            getIt<GetLastSelectedProductCategoryUseCase>(),
        setLastSelectedProductCategory:
            getIt<SetLastSelectedProductCategoryUseCase>(),
        createProduct: getIt<CreateProductUseCase>(),
        updateProduct: getIt<UpdateProductUseCase>(),
        updateProductSalePrice: getIt<UpdateProductSalePriceUseCase>(),
        updateProductPackages: getIt<UpdateProductPackagesUseCase>(),
        getPeople: getIt<GetPeopleUseCase>(),
        createPerson: getIt<CreatePersonUseCase>(),
        updatePerson: getIt<UpdatePersonUseCase>(),
        getVariantAttributes: getIt<GetVariantAttributesUseCase>(),
        createVariantAttribute: getIt<CreateVariantAttributeUseCase>(),
        updateVariantAttribute: getIt<UpdateVariantAttributeUseCase>(),
        createVariantAttributeValue:
            getIt<CreateVariantAttributeValueUseCase>(),
        getVariantAttributeValueUsage:
            getIt<GetVariantAttributeValueUsageUseCase>(),
        updateVariantAttributeValue:
            getIt<UpdateVariantAttributeValueUseCase>(),
        getVariantSkus: getIt<GetVariantSkusUseCase>(),
        saveProductVariants: getIt<SaveProductVariantsUseCase>(),
        setProductTrackStockByVariant:
            getIt<SetProductTrackStockByVariantUseCase>(),
      ),
    );
  }
}
