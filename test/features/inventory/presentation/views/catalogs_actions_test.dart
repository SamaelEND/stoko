import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/presentation/widgets/app_data_table_card.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/presentation/views/packages_view.dart';
import 'package:stoko/features/inventory/presentation/views/products_view.dart';
import 'package:stoko/features/inventory/presentation/widgets/catalog_cards.dart';
import 'package:stoko/features/inventory/presentation/widgets/packages/package_widgets.dart';

import 'catalogs_test_helpers.dart';

void main() {
  testWidgets(
    'acciones independientes de precio de venta y presentaciones actualizan el producto',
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
          name: 'Agua 600ml',
          baseUnit: 'pza',
          allowDecimals: false,
        ),
      );

      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();

      // Acción de precio: el formulario de producto ya no contiene precio.
      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      expect(find.text('Precio de venta (opcional)'), findsNothing);
      expect(find.text('Maneja empaques / presentaciones'), findsNothing);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agua 600ml'));
      await tester.pumpAndSettle();
      expect(find.text('Sin definir'), findsOneWidget);
      expect(find.text('Sin presentaciones asignadas'), findsNothing);
      expect(
        find.text(
          'Sin presentaciones asignadas. Este producto se opera solo en pza.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Definir precio'));
      await tester.pumpAndSettle();
      expect(find.text('Precio de venta'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).last, '18.50');
      await tester.tap(find.text('Guardar precio'));
      await tester.pumpAndSettle();
      expect(cubit.state.products.first.salePrice, Money.parse('18.50'));

      // Acción de presentaciones: permite agregar la misma presentación con distinta cantidad.
      await tester.tap(find.text('Agua 600ml'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar presentaciones'));
      await tester.pumpAndSettle();
      expect(find.text('Presentaciones'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Caja').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Cantidad'),
        '24',
      );
      await tester.tap(find.byTooltip('Agregar a la lista'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Caja').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Cantidad'),
        '12',
      );
      await tester.tap(find.byTooltip('Agregar a la lista'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar presentaciones'));
      await tester.pumpAndSettle();

      final updated = cubit.state.products.first;
      expect(updated.packages, hasLength(2));
      expect(updated.packages.map((p) => p.quantityPerPackage).toSet(), {
        Quantity.fromInt(24),
        Quantity.fromInt(12),
      });
      expect(updated.salePrice, Money.parse('18.50'));
    },
  );

  testWidgets(
    'en móvil las acciones de precio y presentaciones abren bottom sheet',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = buildCatalogsCubit(repository);
      addTearDown(cubit.close);

      await cubit.createCategory(const CreateCategoryParams(name: 'Lácteos'));
      await cubit.createProduct(
        CreateProductParams(
          categoryId: cubit.state.categories.first.id,
          name: 'Agua 600ml',
          baseUnit: 'pza',
          allowDecimals: false,
        ),
      );

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapCatalogsApp(cubit, ProductsView(onGoToCategories: () {})),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Definir precio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Definir precio'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Precio de venta'), findsOneWidget);

      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Editar presentaciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar presentaciones'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Presentaciones'), findsOneWidget);
    },
  );

  testWidgets(
    'PackagesView lista semillas, crea presentación con descripción y usa cards en móvil',
    (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = CatalogsRepositoryImpl(db.catalogsDao);
      final cubit = buildCatalogsCubit(repository);
      addTearDown(cubit.close);
      await cubit.loadAll();

      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrapCatalogsApp(cubit, const PackagesView()));
      await tester.pumpAndSettle();
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.text('Caja'), findsOneWidget);
      expect(find.text('Sistema'), findsOneWidget);

      await tester.tap(find.text('Agregar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Costal');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Bolsa grande de rafia',
      );
      await tester.tap(find.text('Crear presentación'));
      await tester.pumpAndSettle();

      expect(
        cubit.state.packages.any(
          (p) => p.name == 'Costal' && p.description == 'Bolsa grande de rafia',
        ),
        isTrue,
      );
      expect(find.text('Costal'), findsOneWidget);

      // Confirmación al desactivar una presentación.
      await tester.tap(find.byTooltip('Desactivar presentación').first);
      await tester.pumpAndSettle();
      expect(find.text('Desactivar presentación'), findsOneWidget);
      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      expect(cubit.state.packages.any((p) => !p.isActive), isTrue);

      // Móvil: usa PackageCard y no tabla.
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(wrapCatalogsApp(cubit, const PackagesView()));
      await tester.pumpAndSettle();
      expect(find.byType(PackageCard), findsWidgets);
      expect(find.byType(AppDataTableCard), findsNothing);
    },
  );
}
