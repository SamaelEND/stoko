import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/presentation/popovers/app_filter_panel_components.dart';
import 'package:stoko/core/presentation/sheets/app_detail_sheet.dart';
import 'package:stoko/core/presentation/widgets/app_data_table_card.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/presentation/views/categories_view.dart';
import 'package:stoko/features/inventory/presentation/views/packages_view.dart';
import 'package:stoko/features/people/presentation/views/people_view.dart';
import 'package:stoko/features/inventory/presentation/views/products_view.dart';
import 'package:stoko/features/inventory/presentation/widgets/catalog_cards.dart';
import 'package:stoko/features/inventory/presentation/widgets/categories/category_widgets.dart';

import 'catalogs_test_helpers.dart';

void main() {
  testWidgets(
    'muestra empty state de productos con semillas y permite crear categoría y persona',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = buildCatalogsCubit(repository);
      addTearDown(cubit.close);
      await cubit.loadAll();

      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();

      // Las categorías base ya existen, pero aún no hay productos.
      expect(find.text('Aún no hay productos registrados'), findsOneWidget);
      expect(find.text('Crear producto'), findsOneWidget);

      // Crear categoría y verificar que el código se arma en vivo (002 -> REF-002).
      await tester.pumpWidget(wrapCatalogsApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      expect(find.text('General'), findsOneWidget);
      expect(find.text('Sistema'), findsOneWidget);
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      final codeFieldFinder = find.widgetWithText(TextFormField, 'Código');
      expect(
        tester.widget<TextFormField>(codeFieldFinder).controller?.text,
        '002',
      );
      await tester.enterText(find.byType(TextFormField).first, 'Refrescos');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Bebidas frías y refrescos',
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(codeFieldFinder).controller?.text,
        'REF-002',
      );
      await tester.tap(find.text('Crear categoría').last);
      await tester.pumpAndSettle();
      expect(find.text('Refrescos'), findsWidgets);
      expect(find.text('REF-002'), findsOneWidget);
      expect(find.text('Bebidas frías y refrescos'), findsOneWidget);

      // Ir a Personal y agregar una persona desde el botón del header.
      await tester.pumpWidget(wrapCatalogsApp(cubit, const PeopleView()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Pedro');
      await tester.tap(find.text('Agregar persona').last);
      await tester.pumpAndSettle();
      expect(find.text('Pedro'), findsOneWidget);
    },
  );

  testWidgets(
    'usa AppDataTableCard en escritorio y tarjetas en móvil para Catálogo y Categorías',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = buildCatalogsCubit(repository);
      addTearDown(cubit.close);

      await cubit.createCategory(const CreateCategoryParams(name: 'Lácteos'));
      final categoryId = cubit.state.categories.first.id;
      await cubit.createProduct(
        CreateProductParams(
          categoryId: categoryId,
          name: 'Agua Mineral 600ml',
          baseUnit: 'pza',
          allowDecimals: false,
        ),
      );

      // Escritorio: usa AppDataTableCard en Catálogo y Categorías.
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
      expect(find.text('Agua Mineral 600ml'), findsOneWidget);

      await tester.pumpWidget(wrapCatalogsApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.byType(CategoryCard), findsNothing);
      expect(find.text('Lácteos'), findsOneWidget);

      // Móvil: conserva tarjetas en Catálogo y Categorías.
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsOneWidget);
      expect(find.byType(AppDataTableCard), findsNothing);

      await tester.pumpWidget(wrapCatalogsApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryCard), findsWidgets);
      expect(find.byType(AppDataTableCard), findsNothing);
    },
  );

  testWidgets(
    'limita empaques a 2 en tabla, abre detalle adaptativo y confirma activar/desactivar',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = buildCatalogsCubit(repository);
      addTearDown(cubit.close);

      await cubit.createCategory(const CreateCategoryParams(name: 'Refrescos'));
      final categoryId = cubit.state.categories.first.id;
      await cubit.createPackage(const CreatePackageParams(name: 'Six'));
      await cubit.createPackage(const CreatePackageParams(name: 'Caja'));
      await cubit.createPackage(const CreatePackageParams(name: 'Tarima'));
      final packages = cubit.state.packages;
      String packageId(String name) =>
          packages.firstWhere((p) => p.name == name).id;
      await cubit.createProduct(
        CreateProductParams(
          categoryId: categoryId,
          name: 'Cola 600ml',
          baseUnit: 'pza',
          allowDecimals: false,
        ),
      );
      final colaId = cubit.state.products.first.id;
      await cubit.updateProductPackages(
        UpdateProductPackagesParams(
          productId: colaId,
          allowDecimals: false,
          packages: [
            ProductPackage(
              packageId: packageId('Six'),
              name: 'Six',
              quantityPerPackage: Quantity.fromInt(6),
            ),
            ProductPackage(
              packageId: packageId('Caja'),
              name: 'Caja',
              quantityPerPackage: Quantity.fromInt(24),
            ),
            ProductPackage(
              packageId: packageId('Tarima'),
              name: 'Tarima',
              quantityPerPackage: Quantity.fromInt(120),
            ),
          ],
        ),
      );

      // Escritorio: columna Empaques muestra 2 + "+1"; tocar fila abre side sheet con los 3.
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.text('Six (6 pza) · Caja (24 pza) +1'), findsOneWidget);
      expect(find.text('Tarima'), findsNothing);

      await tester.tap(find.text('Cola 600ml'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDetailLayout), findsOneWidget);
      expect(find.text('PRESENTACIONES (3)'), findsOneWidget);
      expect(find.text('Tarima'), findsOneWidget);

      // Pulsar Editar cierra el detalle y abre el formulario de edición.
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDetailLayout), findsNothing);
      expect(find.text('Editar producto'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // Desactivar producto solicita diálogo de confirmación.
      await tester.tap(find.byTooltip('Desactivar producto'));
      await tester.pumpAndSettle();
      expect(find.text('Desactivar producto'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(cubit.state.products.first.isActive, isTrue);

      await tester.tap(find.byTooltip('Desactivar producto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      expect(cubit.state.products.first.isActive, isFalse);

      // Categorías: confirmar desactivar y luego reactivar.
      await tester.pumpWidget(wrapCatalogsApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Desactivar categoría').first);
      await tester.pumpAndSettle();
      expect(find.text('Desactivar categoría'), findsOneWidget);
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      expect(cubit.state.categories.first.isActive, isFalse);

      // Móvil: tocar ProductCard abre detalle en pantalla completa con botón Volver.
      await cubit.toggleProductActive(cubit.state.products.first);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();
      expect(find.byType(AppDetailLayout), findsOneWidget);
      expect(find.byTooltip('Volver'), findsOneWidget);
    },
  );

  testWidgets(
    'permite seleccionar múltiples categorías en el filtro de Catálogo',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = buildCatalogsCubit(repository);
      addTearDown(cubit.close);

      await cubit.createCategory(const CreateCategoryParams(name: 'Refrescos'));
      await cubit.createCategory(const CreateCategoryParams(name: 'Galletas'));
      await cubit.createCategory(const CreateCategoryParams(name: 'Postres'));
      final cats = cubit.state.categories;
      String catId(String name) => cats.firstWhere((c) => c.name == name).id;
      await cubit.createProduct(
        CreateProductParams(
          categoryId: catId('Refrescos'),
          name: 'Cola 600ml',
          baseUnit: 'pza',
        ),
      );
      await cubit.createProduct(
        CreateProductParams(
          categoryId: catId('Galletas'),
          name: 'Papas Sal',
          baseUnit: 'pza',
        ),
      );
      await cubit.createProduct(
        CreateProductParams(
          categoryId: catId('Postres'),
          name: 'Flan Casero',
          baseUnit: 'pza',
        ),
      );

      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Filtros'));
      await tester.pumpAndSettle();
      final refrescosRow = find.widgetWithText(AppFilterCheckRow, 'Refrescos');
      await tester.ensureVisible(refrescosRow);
      await tester.pumpAndSettle();
      await tester.tap(refrescosRow);
      await tester.pumpAndSettle();
      final galletasRow = find.widgetWithText(AppFilterCheckRow, 'Galletas');
      await tester.ensureVisible(galletasRow);
      await tester.pumpAndSettle();
      await tester.tap(galletasRow);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('Cola 600ml'), findsOneWidget);
      expect(find.text('Papas Sal'), findsOneWidget);
      expect(find.text('Flan Casero'), findsNothing);
    },
  );

  testWidgets('preselecciona en Nuevo producto la última categoría elegida', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = CatalogsRepositoryImpl(db.catalogsDao);
    final cubit = buildCatalogsCubit(repository);
    addTearDown(cubit.close);

    await cubit.createCategory(const CreateCategoryParams(name: 'Lácteos'));
    await cubit.createCategory(
      const CreateCategoryParams(name: 'Bebidas Frías'),
    );
    final bebidas = cubit.state.categories.firstWhere(
      (c) => c.name == 'Bebidas Frías',
    );
    await cubit.rememberProductCategory(bebidas.id);

    await tester.pumpWidget(
      wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();

    final dropdown = tester.widget<DropdownMenu<String>>(
      find.byType(DropdownMenu<String>),
    );
    expect(dropdown.initialSelection, bebidas.id);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });

  // Validación responsive (flutter-responsive + break-ui con textos largos).
  const sizes = [
    Size(360, 640), // móvil
    Size(800, 360), // móvil horizontal
    Size(600, 960), // tablet pequeña
    Size(1024, 768), // tablet estándar
    Size(1366, 768), // escritorio
    Size(1920, 1080), // monitor
  ];

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'ProductsView y CategoriesView sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final db = AppDatabase.forTesting(NativeDatabase.memory());
          addTearDown(db.close);
          final repository = CatalogsRepositoryImpl(db.catalogsDao);
          final cubit = buildCatalogsCubit(repository);
          addTearDown(cubit.close);

          await cubit.createCategory(
            const CreateCategoryParams(
              name: 'Refrescos y Bebidas Frías de Temporada Extra Larga',
            ),
          );
          final categoryId = cubit.state.categories.first.id;
          await cubit.createProduct(
            CreateProductParams(
              categoryId: categoryId,
              name: 'Refresco Cola Retornable Familiar Edición Especial 2.5L',
              baseUnit: 'pza',
              allowDecimals: false,
            ),
          );

          await tester.pumpWidget(
            wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            wrapCatalogsApp(cubit, const CategoriesView()),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(wrapCatalogsApp(cubit, const PackagesView()));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
