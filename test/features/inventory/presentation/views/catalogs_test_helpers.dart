import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/package_usecases.dart';
import 'package:stoko/features/people/domain/usecases/person_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/catalogs_cubit.dart';

CatalogsCubit buildCatalogsCubit(CatalogsRepository repository) {
  return CatalogsCubit(
    getCategories: GetCategoriesUseCase(repository),
    createCategory: CreateCategoryUseCase(repository),
    updateCategory: UpdateCategoryUseCase(repository),
    getPackages: GetPackagesUseCase(repository),
    createPackage: CreatePackageUseCase(repository),
    updatePackage: UpdatePackageUseCase(repository),
    getProducts: GetProductsUseCase(repository),
    getLastSelectedProductCategory: GetLastSelectedProductCategoryUseCase(
      repository,
    ),
    setLastSelectedProductCategory: SetLastSelectedProductCategoryUseCase(
      repository,
    ),
    createProduct: CreateProductUseCase(repository),
    updateProduct: UpdateProductUseCase(repository),
    updateProductSalePrice: UpdateProductSalePriceUseCase(repository),
    updateProductPackages: UpdateProductPackagesUseCase(repository),
    getPeople: GetPeopleUseCase(repository),
    createPerson: CreatePersonUseCase(repository),
    updatePerson: UpdatePersonUseCase(repository),
  );
}

Widget wrapCatalogsApp(CatalogsCubit cubit, Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    builder: (context, inner) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2.0,
      child: inner ?? const SizedBox.shrink(),
    ),
    home: BlocProvider<CatalogsCubit>.value(
      value: cubit,
      child: Scaffold(body: child),
    ),
  );
}
