import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/catalogs/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/catalogs/domain/usecases/category_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/person_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/package_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/product_usecases.dart';
import 'package:stoko/features/catalogs/presentation/cubit/catalogs_cubit.dart';
import 'package:stoko/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:stoko/features/inventory/presentation/cubit/sale_cart_cubit.dart';
import 'package:stoko/features/inventory/presentation/views/sales_view.dart';
import 'package:stoko/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:stoko/features/reports/domain/usecases/report_usecases.dart';
import 'package:stoko/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_cubit.dart';

Future<
  ({
    AppDatabase db,
    ServicePointsCubit spCubit,
    CatalogsCubit catCubit,
    InventoryCubit invCubit,
    ReportsCubit reportsCubit,
  })
>
_seedEnv({bool openSession = true}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final catRepo = CatalogsRepositoryImpl(db.catalogsDao);
  final spRepo = ServicePointsRepositoryImpl(
    servicePointsDao: db.servicePointsDao,
    catalogsDao: db.catalogsDao,
    workSessionsDao: db.workSessionsDao,
  );
  final invRepo = InventoryRepositoryImpl(
    movementsDao: db.movementsDao,
    servicePointsDao: db.servicePointsDao,
    catalogsDao: db.catalogsDao,
  );
  final reportsRepo = ReportsRepositoryImpl(
    reportsDao: db.reportsDao,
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
  final reportsCubit = ReportsCubit(
    getReconciliationReport: GetReconciliationReportUseCase(reportsRepo),
    getMovementLog: GetMovementLogUseCase(reportsRepo),
    getConsumptionByPerson: GetConsumptionByPersonUseCase(reportsRepo),
    getWorkSessions: GetWorkSessionsUseCase(spRepo),
    openWorkSession: OpenWorkSessionUseCase(spRepo),
    closeWorkSession: CloseWorkSessionUseCase(spRepo),
  );

  await catCubit.createCategory(const CreateCategoryParams(name: 'Refrescos'));
  await catCubit.createPerson(const CreatePersonParams(name: 'Ana'));
  await catCubit.createProduct(
    CreateProductParams(
      categoryId: catCubit.state.categories.first.id,
      name: 'Coca-Cola 600ml',
      baseUnit: 'pza',
    ),
  );
  await catCubit.createProduct(
    CreateProductParams(
      categoryId: catCubit.state.categories.first.id,
      name: 'Galletas',
      baseUnit: 'pza',
    ),
  );
  final sodaId = catCubit.state.products
      .firstWhere((p) => p.name == 'Coca-Cola 600ml')
      .id;
  final cookiesId = catCubit.state.products
      .firstWhere((p) => p.name == 'Galletas')
      .id;
  await catCubit.updateProductSalePrice(
    UpdateProductSalePriceParams(id: sodaId, salePrice: Money.parse('30.00')),
  );
  await catCubit.updateProductSalePrice(
    UpdateProductSalePriceParams(
      id: cookiesId,
      salePrice: Money.parse('15.00'),
    ),
  );
  await spCubit.createServicePoint(
    CreateServicePointParams(
      name: 'Feria Sábado',
      startDate: DateTime(2026, 12, 10),
    ),
  );
  final pointId = spCubit.state.activePoint!.id;
  final products = catCubit.state.products;
  final soda = products.firstWhere((p) => p.name == 'Coca-Cola 600ml');
  final cookies = products.firstWhere((p) => p.name == 'Galletas');
  // Refrescos surtidos a Venta (20 pza) y galletas solo en Bodega (5 pza).
  await invCubit.registerMovement(
    RegisterMovementRequest(
      servicePointId: pointId,
      product: soda,
      type: MovementType.purchase,
      zone: StockZone.sales,
      inputQuantity: Quantity.fromInt(20),
      createdAt: DateTime(2026, 12, 10, 9),
    ),
  );
  await invCubit.registerMovement(
    RegisterMovementRequest(
      servicePointId: pointId,
      product: cookies,
      type: MovementType.purchase,
      zone: StockZone.warehouse,
      inputQuantity: Quantity.fromInt(5),
      createdAt: DateTime(2026, 12, 10, 9, 30),
    ),
  );
  if (openSession) {
    await reportsCubit.openWorkSession(
      servicePointId: pointId,
      description: 'Jornada',
      openedAt: DateTime.utc(2026, 12, 10, 10),
    );
  }

  return (
    db: db,
    spCubit: spCubit,
    catCubit: catCubit,
    invCubit: invCubit,
    reportsCubit: reportsCubit,
  );
}

Widget _buildTestApp({
  required ServicePointsCubit spCubit,
  required CatalogsCubit catCubit,
  required InventoryCubit invCubit,
  required ReportsCubit reportsCubit,
  required SaleCartCubit cartCubit,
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
        BlocProvider<ServicePointsCubit>.value(value: spCubit),
        BlocProvider<CatalogsCubit>.value(value: catCubit),
        BlocProvider<InventoryCubit>.value(value: invCubit),
        BlocProvider<ReportsCubit>.value(value: reportsCubit),
        BlocProvider<SaleCartCubit>.value(value: cartCubit),
      ],
      child: SalesView(onGoToServicePoints: () {}, onGoToCatalog: () {}),
    ),
  );
}

void main() {
  testWidgets(
    'escritorio: tarjetas de productos surtidos, panel lateral, confirmación y venta registrada',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      final cartCubit = SaleCartCubit();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);
      addTearDown(env.reportsCubit.close);
      addTearDown(cartCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          spCubit: env.spCubit,
          catCubit: env.catCubit,
          invCubit: env.invCubit,
          reportsCubit: env.reportsCubit,
          cartCubit: cartCubit,
        ),
      );
      await tester.pumpAndSettle();

      // Solo se muestra el producto surtido a Venta; el de Bodega no aparece.
      expect(find.text('Coca-Cola 600ml'), findsWidgets);
      expect(find.text('Galletas'), findsNothing);
      final sodaId = env.invCubit.state.items
          .firstWhere((item) => item.product.name == 'Coca-Cola 600ml')
          .product
          .id;
      final badgeFinder = find.byKey(
        ValueKey<String>('sales-cart-badge-$sodaId:0'),
      );
      // Sin productos en carrito no hay panel lateral, barra inferior ni badge.
      expect(find.textContaining('Carrito ('), findsNothing);
      expect(badgeFinder, findsNothing);
      expect(find.textContaining('En carrito:'), findsNothing);

      await tester.ensureVisible(find.text('Agregar al carrito').first);
      await tester.tap(find.text('Agregar al carrito').first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Agregar'),
        ),
      );
      await tester.pumpAndSettle();

      // Al agregar aparece el panel lateral fijo con total y badge sobre la imagen.
      expect(find.text('Carrito (1)'), findsOneWidget);
      expect(find.text('Coca-Cola 600ml'), findsNWidgets(2));
      expect(find.text('Subtotal'), findsOneWidget);
      expect(find.text('\$30.00'), findsNWidgets(3));
      expect(badgeFinder, findsOneWidget);
      expect(
        find.descendant(of: badgeFinder, matching: find.text('1')),
        findsOneWidget,
      );

      await tester.tap(find.text('Registrar venta'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmar venta'), findsOneWidget);
      expect(find.textContaining('Total: \$30.00'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Registrar venta'),
        ),
      );
      await tester.pumpAndSettle();

      // Carrito limpio, panel y badge ocultos y venta registrada.
      expect(find.textContaining('Carrito ('), findsNothing);
      expect(badgeFinder, findsNothing);
      expect(cartCubit.state.isEmpty, isTrue);
      final sodaItem = env.invCubit.state.items.firstWhere(
        (item) => item.product.name == 'Coca-Cola 600ml',
      );
      expect(sodaItem.salesStock, Quantity.fromInt(19));
      final saleMovements = env.reportsCubit.state.movementLog
          .where((entry) => entry.movement.type == MovementType.sale)
          .toList();
      expect(saleMovements, hasLength(1));
      expect(saleMovements.single.movement.quantity, Quantity.fromInt(1));
      expect(saleMovements.single.movement.totalCost, Money.parse('30.00'));
    },
  );

  testWidgets(
    'móvil: barra de resumen abre bottom sheet editable, aumenta cantidad y vacía carrito',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      final cartCubit = SaleCartCubit();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);
      addTearDown(env.reportsCubit.close);
      addTearDown(cartCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          spCubit: env.spCubit,
          catCubit: env.catCubit,
          invCubit: env.invCubit,
          reportsCubit: env.reportsCubit,
          cartCubit: cartCubit,
        ),
      );
      await tester.pumpAndSettle();

      final sodaId = env.invCubit.state.items
          .firstWhere((item) => item.product.name == 'Coca-Cola 600ml')
          .product
          .id;
      final badgeFinder = find.byKey(
        ValueKey<String>('sales-cart-badge-$sodaId:0'),
      );
      expect(find.text('Ver carrito'), findsNothing);
      expect(badgeFinder, findsNothing);
      await tester.ensureVisible(find.text('Agregar al carrito').first);
      await tester.tap(find.text('Agregar al carrito').first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Agregar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 producto'), findsOneWidget);
      expect(find.text('Ver carrito'), findsOneWidget);
      expect(badgeFinder, findsOneWidget);
      expect(
        find.descendant(of: badgeFinder, matching: find.text('1')),
        findsOneWidget,
      );
      await tester.tap(find.text('Ver carrito'));
      await tester.pumpAndSettle();

      expect(find.text('Carrito (1)'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byTooltip('Aumentar cantidad'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('\$60.00'), findsWidgets);
      expect(
        find.descendant(of: badgeFinder, matching: find.text('2')),
        findsOneWidget,
      );

      expect(find.text('Vaciar carrito'), findsNothing);
      await tester.tap(find.byTooltip('Vaciar carrito'));
      await tester.pumpAndSettle();
      expect(find.text('El carrito está vacío.'), findsOneWidget);
      expect(badgeFinder, findsNothing);
    },
  );

  testWidgets(
    'sin sesión activa se muestran tarjetas y el panel invita a iniciar sesión',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv(openSession: false);
      final cartCubit = SaleCartCubit();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);
      addTearDown(env.reportsCubit.close);
      addTearDown(cartCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          spCubit: env.spCubit,
          catCubit: env.catCubit,
          invCubit: env.invCubit,
          reportsCubit: env.reportsCubit,
          cartCubit: cartCubit,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Sin sesión activa'), findsOneWidget);
      await tester.ensureVisible(find.text('Agregar al carrito').first);
      await tester.tap(find.text('Agregar al carrito').first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Agregar'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Carrito (1)'), findsOneWidget);
      expect(find.text('Iniciar sesión'), findsWidgets);
    },
  );

  const sizes = [
    Size(360, 640),
    Size(800, 360),
    Size(600, 960),
    Size(1024, 768),
    Size(1366, 768),
  ];

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'SalesView sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final env = await _seedEnv();
          final cartCubit = SaleCartCubit();
          addTearDown(env.db.close);
          addTearDown(env.spCubit.close);
          addTearDown(env.catCubit.close);
          addTearDown(env.invCubit.close);
          addTearDown(env.reportsCubit.close);
          addTearDown(cartCubit.close);

          await tester.pumpWidget(
            _buildTestApp(
              spCubit: env.spCubit,
              catCubit: env.catCubit,
              invCubit: env.invCubit,
              reportsCubit: env.reportsCubit,
              cartCubit: cartCubit,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final soda = env.invCubit.state.items.firstWhere(
            (item) => item.product.name == 'Coca-Cola 600ml',
          );
          cartCubit.addItem(soda, Quantity.fromInt(1));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final cartTrigger = find.text('Ver carrito').evaluate().isNotEmpty
              ? find.text('Ver carrito')
              : find.byTooltip('Ver carrito');
          if (cartTrigger.evaluate().isNotEmpty) {
            await tester.tap(cartTrigger.first);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  }
}
