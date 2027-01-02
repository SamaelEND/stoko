import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/presentation/widgets/app_data_table_card.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stoko/features/people/domain/usecases/person_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/package_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/catalogs_cubit.dart';
import 'package:stoko/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:stoko/features/inventory/presentation/views/inventory_dashboard_view.dart';
import 'package:stoko/features/inventory/presentation/widgets/stock/inventory_product_card.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_cubit.dart';

Widget _buildTestApp({
  required ServicePointsCubit servicePointsCubit,
  required CatalogsCubit catalogsCubit,
  required InventoryCubit inventoryCubit,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2.0,
      child: child ?? const SizedBox.shrink(),
    ),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ServicePointsCubit>.value(value: servicePointsCubit),
        BlocProvider<CatalogsCubit>.value(value: catalogsCubit),
        BlocProvider<InventoryCubit>.value(value: inventoryCubit),
      ],
      child: InventoryDashboardView(
        onGoToServicePoints: () {},
        onGoToProducts: () {},
        onOpenReportLog: () {},
      ),
    ),
  );
}

Future<
  ({
    AppDatabase db,
    ServicePointsCubit spCubit,
    CatalogsCubit catCubit,
    InventoryCubit invCubit,
  })
>
_seedEnv({bool withInitialPurchase = false}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final catRepo = CatalogsRepositoryImpl(db.catalogsDao);
  final spRepo = ServicePointsRepositoryImpl(
    servicePointsDao: db.servicePointsDao,
    catalogsDao: db.catalogsDao,
  );
  final invRepo = InventoryRepositoryImpl(
    movementsDao: db.movementsDao,
    servicePointsDao: db.servicePointsDao,
    catalogsDao: db.catalogsDao,
  );

  final catCubit = CatalogsCubit(
    getCategories: GetCategoriesUseCase(catRepo),
    getCategoryCodes: GetCategoryCodesUseCase(catRepo),
    createCategory: CreateCategoryUseCase(catRepo),
    updateCategory: UpdateCategoryUseCase(catRepo),
    getPackages: GetPackagesUseCase(catRepo),
    createPackage: CreatePackageUseCase(catRepo),
    updatePackage: UpdatePackageUseCase(catRepo),
    getProducts: GetProductsUseCase(catRepo),
    createProduct: CreateProductUseCase(catRepo),
    updateProduct: UpdateProductUseCase(catRepo),
    updateProductSalePrice: UpdateProductSalePriceUseCase(catRepo),
    updateProductPackages: UpdateProductPackagesUseCase(catRepo),
    getPeople: GetPeopleUseCase(catRepo),
    createPerson: CreatePersonUseCase(catRepo),
    updatePerson: UpdatePersonUseCase(catRepo),
  );
  final spCubit = ServicePointsCubit(
    getServicePoints: GetServicePointsUseCase(spRepo),
    getCarryOverCandidates: GetCarryOverCandidatesUseCase(spRepo),
    createServicePoint: CreateServicePointUseCase(spRepo),
    closeServicePoint: CloseServicePointUseCase(spRepo),
    getActiveServicePointId: GetActiveServicePointIdUseCase(spRepo),
    setActiveServicePointId: SetActiveServicePointIdUseCase(spRepo),
  );
  final invCubit = InventoryCubit(
    getPointInventory: GetPointInventoryUseCase(invRepo),
    getRecentMovements: GetRecentMovementsUseCase(invRepo),
    registerMovement: RegisterMovementUseCase(invRepo),
    registerSale: RegisterSaleUseCase(invRepo),
    registerPhysicalCount: RegisterPhysicalCountUseCase(invRepo),
  );

  await catCubit.createCategory(const CreateCategoryParams(name: 'Refrescos'));
  await catCubit.createPerson(const CreatePersonParams(name: 'Pedro'));
  await catCubit.createProduct(
    CreateProductParams(
      categoryId: catCubit.state.categories.first.id,
      name: 'Coca-Cola 600ml Retornable',
      baseUnit: 'pza',
      allowDecimals: false,
    ),
  );
  final productId = catCubit.state.products.first.id;
  final caja = await db.catalogsDao.insertPackage(
    const CreatePackageDaoParams(name: 'Caja 24'),
  );
  final reja = await db.catalogsDao.insertPackage(
    const CreatePackageDaoParams(name: 'Reja 8'),
  );
  await catCubit.updateProductPackages(
    UpdateProductPackagesParams(
      productId: productId,
      allowDecimals: false,
      packages: [
        ProductPackage(
          packageId: caja.id,
          name: 'Caja 24',
          quantityPerPackage: Quantity.fromInt(24),
        ),
        ProductPackage(
          packageId: reja.id,
          name: 'Reja 8',
          quantityPerPackage: Quantity.fromInt(8),
        ),
      ],
    ),
  );
  await spCubit.createServicePoint(
    CreateServicePointParams(
      name: 'Feria Sábado',
      startDate: DateTime(2026, 12, 10),
    ),
  );

  if (withInitialPurchase) {
    await invRepo.recordMovement(
      RecordMovementParams(
        servicePointId: spCubit.state.servicePoints.first.id,
        productId: catCubit.state.products.first.id,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantity: Quantity.fromInt(48),
        createdAt: DateTime(2026, 12, 10),
      ),
    );
  }

  return (db: db, spCubit: spCubit, catCubit: catCubit, invCubit: invCubit);
}

void main() {
  testWidgets(
    'oculta insumos sin compra previa, muestra tabla con equivalencia al comprar y soporta Surtir/Merma',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          servicePointsCubit: env.spCubit,
          catalogsCubit: env.catCubit,
          inventoryCubit: env.invCubit,
        ),
      );
      await tester.pumpAndSettle();

      // Sin compra previa, el insumo no aparece aún en Existencias.
      expect(find.text('Sin existencias en Feria Sábado'), findsOneWidget);
      expect(find.text('Coca-Cola 600ml Retornable'), findsNothing);

      // Registrar compra desde el estado vacío guiado (o botón Comprar).
      await tester.tap(find.text('Registrar compra'));
      await tester.pumpAndSettle();

      // En Compra (escritorio por defecto 800x600): abre Dialog, no BottomSheet.
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);

      // Seleccionar el producto en el modal global de Compra.
      await tester.tap(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(TextField),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Coca-Cola 600ml Retornable').last);
      await tester.pumpAndSettle();

      expect(find.text('Caja 24 (24 pza)'), findsOneWidget);
      expect(find.text('Reja 8 (8 pza)'), findsOneWidget);
      expect(find.text('Personal (opcional)'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextField, 'Cantidad en Caja 24'),
        '2',
      );
      await tester.pumpAndSettle();
      expect(find.text('1 Caja 24 = 24 pza · Total: 48 pza'), findsOneWidget);

      await tester.ensureVisible(find.text('Registrar compra').last);
      await tester.tap(find.text('Registrar compra').last);
      await tester.pumpAndSettle();

      // Al comprar, aparece en AppDataTableCard con Bodega + subtexto de empaque e iconos con tooltip.
      expect(find.byType(AppDataTableCard), findsOneWidget);
      expect(find.byType(InventoryProductCard), findsNothing);
      expect(find.text('Coca-Cola 600ml Retornable'), findsOneWidget);
      expect(find.text('48 pza'), findsWidgets);
      expect(find.text('2 Caja 24'), findsOneWidget);
      expect(find.byTooltip('Comprar'), findsOneWidget);
      expect(find.byTooltip('Surtir'), findsOneWidget);

      // En Surtir a Venta desde el icono de fila: selecciona Reja 8 y descuenta de Bodega.
      await tester.tap(find.byTooltip('Surtir'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reja 8 (8 pza)'));
      await tester.pumpAndSettle();
      expect(find.text('1 Reja 8 equivale a 8 pza'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Cantidad en Reja 8'),
        '2',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('1 Reja 8 = 8 pza · Descuenta 16 pza de Bodega → Venta'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Surtir a Venta').last);
      await tester.tap(find.text('Surtir a Venta').last);
      await tester.pumpAndSettle();

      expect(find.text('32 pza'), findsOneWidget);
      expect(find.text('16 pza'), findsOneWidget);

      // En Merma: tampoco debe aparecer el selector de personal.
      await tester.tap(find.byTooltip('Más movimientos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Merma'));
      await tester.pumpAndSettle();

      expect(find.text('Personal (opcional)'), findsNothing);
    },
  );

  testWidgets(
    'en móvil conserva InventoryProductCard con Comprar y Surtir, Vender no aparece y Comprar abre BottomSheet',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv(withInitialPurchase: true);
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          servicePointsCubit: env.spCubit,
          catalogsCubit: env.catCubit,
          inventoryCubit: env.invCubit,
        ),
      );
      await tester.pumpAndSettle();

      // Móvil conserva tarjeta, no tabla.
      expect(find.byType(InventoryProductCard), findsOneWidget);
      expect(find.byType(AppDataTableCard), findsNothing);
      expect(find.text('Vender'), findsNothing);
      expect(find.text('Comprar'), findsOneWidget);
      expect(find.text('Surtir'), findsOneWidget);

      // En móvil abrir Comprar debe usar BottomSheet (no Dialog).
      await tester.tap(find.text('Comprar'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();

      // Speed-Dial FAB en móvil despliega las 2 tarjetitas (Comprar y Surtir a Venta).
      await tester.tap(find.byTooltip('Comprar o surtir'));
      await tester.pumpAndSettle();
      expect(find.text('Surtir a Venta'), findsOneWidget);
    },
  );

  const sizes = [
    Size(360, 640),
    Size(800, 360),
    Size(600, 960),
    Size(1024, 768),
    Size(1366, 768),
    Size(1920, 1080),
  ];

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'InventoryDashboardView sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final env = await _seedEnv(withInitialPurchase: true);
          addTearDown(env.db.close);
          addTearDown(env.spCubit.close);
          addTearDown(env.catCubit.close);
          addTearDown(env.invCubit.close);

          await tester.pumpWidget(
            _buildTestApp(
              servicePointsCubit: env.spCubit,
              catalogsCubit: env.catCubit,
              inventoryCubit: env.invCubit,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
