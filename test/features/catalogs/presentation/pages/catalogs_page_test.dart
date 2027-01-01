import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/presentation/popovers/app_filter_panel_components.dart';
import 'package:stoko/core/presentation/sheets/app_detail_sheet.dart';
import 'package:stoko/core/presentation/widgets/app_data_table_card.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/catalogs/domain/entities/product_package.dart';
import 'package:stoko/features/catalogs/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/catalogs/domain/usecases/category_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/person_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/product_usecases.dart';
import 'package:stoko/features/catalogs/presentation/cubit/catalogs_cubit.dart';
import 'package:stoko/features/catalogs/presentation/views/categories_view.dart';
import 'package:stoko/features/catalogs/presentation/views/people_view.dart';
import 'package:stoko/features/catalogs/presentation/views/products_view.dart';
import 'package:stoko/features/catalogs/presentation/widgets/catalog_cards.dart';

CatalogsCubit _buildCubit(CatalogsRepository repository) {
  return CatalogsCubit(
    getCategories: GetCategoriesUseCase(repository),
    createCategory: CreateCategoryUseCase(repository),
    updateCategory: UpdateCategoryUseCase(repository),
    getProducts: GetProductsUseCase(repository),
    getLastSelectedProductCategory: GetLastSelectedProductCategoryUseCase(
      repository,
    ),
    setLastSelectedProductCategory: SetLastSelectedProductCategoryUseCase(
      repository,
    ),
    createProduct: CreateProductUseCase(repository),
    updateProduct: UpdateProductUseCase(repository),
    getPeople: GetPeopleUseCase(repository),
    createPerson: CreatePersonUseCase(repository),
    updatePerson: UpdatePersonUseCase(repository),
  );
}

Widget _wrapApp(CatalogsCubit cubit, Widget child) {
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

void main() {
  testWidgets(
    'muestra empty state guiado y permite crear categoría, producto y persona',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = _buildCubit(repository);
      addTearDown(cubit.close);
      await cubit.loadAll();

      var navigatedToCategories = false;
      await tester.pumpWidget(
        _wrapApp(
          cubit,
          ProductsView(onGoToCategories: () => navigatedToCategories = true),
        ),
      );
      await tester.pumpAndSettle();

      // Sin categorías, Productos guía al usuario a crear una categoría primero.
      expect(find.text('Primero crea una categoría'), findsOneWidget);
      await tester.tap(find.text('Ir a categorías'));
      await tester.pumpAndSettle();
      expect(navigatedToCategories, isTrue);

      // Crear categoría y verificar que el código se arma en vivo (001 -> REF-001).
      await tester.pumpWidget(_wrapApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crear categoría'));
      await tester.pumpAndSettle();
      final codeFieldFinder = find.widgetWithText(TextFormField, 'Código');
      expect(
        tester.widget<TextFormField>(codeFieldFinder).controller?.text,
        '001',
      );
      await tester.enterText(find.byType(TextFormField).first, 'Refrescos');
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(codeFieldFinder).controller?.text,
        'REF-001',
      );
      await tester.tap(find.text('Crear categoría').last);
      await tester.pumpAndSettle();
      expect(find.text('Refrescos'), findsWidgets);
      expect(find.text('REF-001'), findsOneWidget);

      // Ir a Personal y agregar una persona desde el botón del header.
      await tester.pumpWidget(_wrapApp(cubit, const PeopleView()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nueva persona'));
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
      final cubit = _buildCubit(repository);
      addTearDown(cubit.close);

      await cubit.createCategory(const CreateCategoryParams(name: 'Bebidas'));
      final categoryId = cubit.state.categories.first.id;
      await cubit.createProduct(
        CreateProductParams(
          categoryId: categoryId,
          name: 'Agua Mineral 600ml',
          baseUnit: 'pza',
          allowDecimals: false,
          packageName: 'Caja',
          quantityPerPackage: Quantity.fromInt(24),
        ),
      );

      // Escritorio: usa AppDataTableCard en Catálogo y Categorías.
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrapApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.byType(ProductCard), findsNothing);
      expect(find.text('Agua Mineral 600ml'), findsOneWidget);

      await tester.pumpWidget(_wrapApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.byType(CategoryCard), findsNothing);
      expect(find.text('Bebidas'), findsOneWidget);

      // Móvil: conserva tarjetas en Catálogo y Categorías.
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(
        _wrapApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsOneWidget);
      expect(find.byType(AppDataTableCard), findsNothing);

      await tester.pumpWidget(_wrapApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryCard), findsOneWidget);
      expect(find.byType(AppDataTableCard), findsNothing);
    },
  );

  testWidgets(
    'limita empaques a 2 en tabla, abre detalle adaptativo y confirma activar/desactivar',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = _buildCubit(repository);
      addTearDown(cubit.close);

      await cubit.createCategory(const CreateCategoryParams(name: 'Refrescos'));
      final categoryId = cubit.state.categories.first.id;
      await cubit.createProduct(
        CreateProductParams(
          categoryId: categoryId,
          name: 'Cola 600ml',
          baseUnit: 'pza',
          allowDecimals: false,
          packages: [
            ProductPackage(
              productId: 0,
              name: 'Six',
              quantityPerPackage: Quantity.fromInt(6),
            ),
            ProductPackage(
              productId: 0,
              name: 'Caja',
              quantityPerPackage: Quantity.fromInt(24),
            ),
            ProductPackage(
              productId: 0,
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
        _wrapApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.text('Six (6 pza) · Caja (24 pza) +1'), findsOneWidget);
      expect(find.text('Tarima'), findsNothing);

      await tester.tap(find.text('Cola 600ml'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDetailLayout), findsOneWidget);
      expect(find.text('EMPAQUES (3)'), findsOneWidget);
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
      await tester.pumpWidget(_wrapApp(cubit, const CategoriesView()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Desactivar categoría'));
      await tester.pumpAndSettle();
      expect(find.text('Desactivar categoría'), findsOneWidget);
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      expect(cubit.state.categories.first.isActive, isFalse);

      // Móvil: tocar ProductCard abre detalle en pantalla completa con botón Volver.
      await cubit.toggleProductActive(cubit.state.products.first);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(
        _wrapApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();
      expect(find.byType(AppDetailLayout), findsOneWidget);
      expect(find.byTooltip('Volver'), findsOneWidget);
    },
  );

  testWidgets(
    'PeopleView usa AppDataTableCard en escritorio, PersonCard en móvil y confirma al desactivar',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = _buildCubit(repository);
      addTearDown(cubit.close);

      await cubit.createPerson(
        const CreatePersonParams(name: 'María López', alias: 'Mari'),
      );

      // Escritorio: tabla con confirmar desactivar.
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapApp(cubit, const PeopleView()));
      await tester.pumpAndSettle();
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.byType(PersonCard), findsNothing);
      expect(find.text('María López'), findsOneWidget);
      expect(find.text('Mari'), findsOneWidget);

      await tester.tap(find.byTooltip('Desactivar persona'));
      await tester.pumpAndSettle();
      expect(find.text('Desactivar persona'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(cubit.state.people.first.isActive, isTrue);

      await tester.tap(find.byTooltip('Desactivar persona'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      expect(cubit.state.people.first.isActive, isFalse);

      // Móvil: conserva PersonCard.
      await cubit.togglePersonActive(cubit.state.people.first);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(_wrapApp(cubit, const PeopleView()));
      await tester.pumpAndSettle();
      expect(find.byType(PersonCard), findsOneWidget);
      expect(find.byType(AppDataTableCard), findsNothing);
    },
  );

  testWidgets(
    'permite seleccionar múltiples categorías en el filtro de Catálogo',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = _buildCubit(repository);
      addTearDown(cubit.close);

      await cubit.createCategory(const CreateCategoryParams(name: 'Refrescos'));
      await cubit.createCategory(const CreateCategoryParams(name: 'Botanas'));
      await cubit.createCategory(const CreateCategoryParams(name: 'Postres'));
      final cats = cubit.state.categories;
      int catId(String name) => cats.firstWhere((c) => c.name == name).id;
      await cubit.createProduct(
        CreateProductParams(
          categoryId: catId('Refrescos'),
          name: 'Cola 600ml',
          baseUnit: 'pza',
        ),
      );
      await cubit.createProduct(
        CreateProductParams(
          categoryId: catId('Botanas'),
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
        _wrapApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Filtros'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppFilterCheckRow, 'Refrescos'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppFilterCheckRow, 'Botanas'));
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
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = CatalogsRepositoryImpl(db.catalogsDao);
    final cubit = _buildCubit(repository);
    addTearDown(cubit.close);

    await cubit.createCategory(const CreateCategoryParams(name: 'Abarrotes'));
    await cubit.createCategory(const CreateCategoryParams(name: 'Bebidas'));
    final bebidas = cubit.state.categories.firstWhere(
      (c) => c.name == 'Bebidas',
    );
    await cubit.rememberProductCategory(bebidas.id);

    await tester.pumpWidget(
      _wrapApp(cubit, ProductsView(onGoToCategories: () {})),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();

    final dropdown = tester.widget<DropdownMenu<int>>(
      find.byType(DropdownMenu<int>),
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
          final cubit = _buildCubit(repository);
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
              packageName: 'Caja',
              quantityPerPackage: Quantity.fromInt(24),
            ),
          );

          await tester.pumpWidget(
            _wrapApp(cubit, ProductsView(onGoToCategories: () {})),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(_wrapApp(cubit, const CategoriesView()));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
