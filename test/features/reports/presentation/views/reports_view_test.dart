import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/presentation/popovers/app_filter_panel_components.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stoko/features/people/domain/usecases/person_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/package_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/catalogs_cubit.dart';
import 'package:stoko/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:stoko/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:stoko/features/reports/domain/usecases/report_usecases.dart';
import 'package:stoko/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:stoko/features/reports/presentation/views/reports_view.dart';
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
    ReportsCubit repCubit,
  })
>
_seedEnv() async {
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
  final repRepo = ReportsRepositoryImpl(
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
  final repCubit = ReportsCubit(
    getReconciliationReport: GetReconciliationReportUseCase(repRepo),
    getMovementLog: GetMovementLogUseCase(repRepo),
    getConsumptionByPerson: GetConsumptionByPersonUseCase(repRepo),
    getReconciliationSnapshots: GetReconciliationSnapshotsUseCase(repRepo),
    saveReconciliationSnapshot: SaveReconciliationSnapshotUseCase(repRepo),
  );

  await catCubit.createCategory(const CreateCategoryParams(name: 'Refrescos'));
  await catCubit.createProduct(
    CreateProductParams(
      categoryId: catCubit.state.categories.first.id,
      name: 'Coca-Cola 600ml',
      baseUnit: 'pza',
    ),
  );
  await catCubit.createPerson(
    const CreatePersonParams(name: 'Pedro Hernández', alias: 'Pete'),
  );
  await spCubit.createServicePoint(
    CreateServicePointParams(
      name: 'Feria Sábado',
      startDate: DateTime(2026, 12, 12),
    ),
  );

  final pointId = spCubit.state.activePointId!;
  final productId = catCubit.state.products.first.id;
  final personId = catCubit.state.people.first.id;

  await db.movementsDao.recordMovement(
    RecordMovementDaoParams(
      servicePointId: pointId,
      productId: productId,
      type: MovementType.purchase,
      zone: StockZone.warehouse,
      quantityThousandths: 24000,
      totalCostCents: 24000,
      createdAt: DateTime(2026, 12, 12, 9),
    ),
  );
  await db.movementsDao.recordMovement(
    RecordMovementDaoParams(
      servicePointId: pointId,
      productId: productId,
      personId: personId,
      type: MovementType.internalUse,
      zone: StockZone.warehouse,
      quantityThousandths: 2000,
      createdAt: DateTime(2026, 12, 12, 10),
    ),
  );

  return (
    db: db,
    spCubit: spCubit,
    catCubit: catCubit,
    invCubit: invCubit,
    repCubit: repCubit,
  );
}

Widget _wrapApp(
  ({
    AppDatabase db,
    ServicePointsCubit spCubit,
    CatalogsCubit catCubit,
    InventoryCubit invCubit,
    ReportsCubit repCubit,
  })
  env, {
  ReportSection initialSection = ReportSection.reconciliation,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2.0,
      child: child ?? const SizedBox.shrink(),
    ),
    home: Scaffold(
      body: MultiBlocProvider(
        providers: [
          BlocProvider<ServicePointsCubit>.value(value: env.spCubit),
          BlocProvider<CatalogsCubit>.value(value: env.catCubit),
          BlocProvider<InventoryCubit>.value(value: env.invCubit),
          BlocProvider<ReportsCubit>.value(value: env.repCubit),
        ],
        child: ReportsView(
          initialSection: initialSection,
          onGoToServicePoints: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'muestra las 3 sub-secciones: Corte (3 segmentos), Bitácora y Consumos',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);
      addTearDown(env.repCubit.close);

      await tester.pumpWidget(_wrapApp(env));
      await tester.pumpAndSettle();

      expect(find.text('Por producto'), findsOneWidget);
      expect(find.text('Por categoría'), findsOneWidget);
      expect(find.text('Cortes (0)'), findsOneWidget);
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.textContaining('Coca-Cola 600ml'), findsOneWidget);

      // En "Por producto" no se muestra el menú de exportación (solo en "Cortes").
      expect(find.byTooltip('Más opciones'), findsNothing);

      // Al cambiar al segmento "Cortes", aparece el estado vacío y el menú de exportación.
      await tester.tap(find.text('Cortes (0)'));
      await tester.pumpAndSettle();
      expect(find.text('Sin cortes guardados'), findsOneWidget);
      expect(find.byTooltip('Más opciones'), findsOneWidget);

      await tester.pumpWidget(_wrapApp(env, initialSection: ReportSection.log));
      await tester.pumpAndSettle();
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('Compra'), findsOneWidget);

      // En Bitácora: ningún acordeón inicia abierto y al marcar una opción no se cierra.
      await tester.tap(find.text('Filtros'));
      await tester.pumpAndSettle();
      expect(find.byType(AppFilterCheckRow), findsNothing);
      await tester.tap(find.text('TIPO DE MOVIMIENTO'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppFilterCheckRow, 'Compra'));
      await tester.pumpAndSettle();
      final internalUseRow = find.widgetWithText(
        AppFilterCheckRow,
        'Uso interno',
      );
      expect(internalUseRow, findsOneWidget);
      await tester.ensureVisible(internalUseRow);
      await tester.tap(internalUseRow);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      expect(find.text('Copiar resumen'), findsNothing);
      expect(find.text('Exportar CSV'), findsOneWidget);
      expect(find.text('Exportar PDF'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrapApp(env, initialSection: ReportSection.sales),
      );
      await tester.pumpAndSettle();
      expect(find.text('Historial de ventas'), findsOneWidget);
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      expect(find.text('Exportar CSV'), findsOneWidget);
      expect(find.text('Exportar PDF'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrapApp(env, initialSection: ReportSection.consumption),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('Pete'), findsOneWidget);
      expect(find.text('2 pza'), findsOneWidget);
    },
  );

  testWidgets(
    'en móvil muestra NavigationBar de 3 opciones (Corte, Bitácora, Consumos)',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);
      addTearDown(env.repCubit.close);

      await tester.pumpWidget(_wrapApp(env));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Corte'), findsWidgets);
      expect(find.text('Bitácora'), findsOneWidget);
      expect(find.text('Consumos'), findsOneWidget);
      expect(find.text('Historial'), findsNothing);
      expect(find.text('Por producto'), findsOneWidget);
      expect(find.text('Por categoría'), findsOneWidget);
      expect(find.byTooltip('Hacer corte'), findsOneWidget);
      expect(find.text('Sin corte'), findsOneWidget);

      await tester.tap(find.text('Por categoría'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hacer corte'), findsOneWidget);
      expect(find.text('Sin corte'), findsOneWidget);
    },
  );

  testWidgets(
    'permite hacer corte por producto con nota obligatoria en diferencia sin modificar stock, y por categoría con modal de exportación',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);
      addTearDown(env.repCubit.close);

      await tester.pumpWidget(_wrapApp(env));
      await tester.pumpAndSettle();

      // 1. Hacer corte por producto (sistema: 22 Bodega / 0 Venta = 22 Total).
      await tester.tap(find.text('Hacer corte'));
      await tester.pumpAndSettle();
      expect(find.text('EXISTENCIAS EN SISTEMA'), findsOneWidget);

      // Reportamos 20 (faltan 2 pza) sin nota -> debe bloquear y pedir descripción obligatoria.
      await tester.enterText(
        find.widgetWithText(TextField, 'Conteo manual (total) en pza'),
        '20',
      );
      await tester.pumpAndSettle();
      expect(find.text('Faltan 2 pza'), findsOneWidget);

      await tester.tap(find.text('Guardar corte'));
      await tester.pumpAndSettle();
      expect(find.textContaining('descripción obligatoria'), findsOneWidget);

      // Agregamos descripción y guardamos.
      await tester.enterText(
        find.widgetWithText(TextField, 'Descripción / motivo (obligatorio)'),
        'Faltaron 2 botellas por revisar',
      );
      await tester.tap(find.text('Guardar corte'));
      await tester.pumpAndSettle();

      // El stock NO se modificó: sigue en 22 pza en el sistema.
      expect(find.text('22 pza'), findsWidgets);
      expect(find.text('Cortes (1)'), findsOneWidget);

      // Filtrar en Por producto: "Sin corte hoy" oculta el producto recién cortado; "Cortados hoy" lo muestra.
      await tester.tap(find.text('Filtros'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sin corte hoy'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Sin resultados'), findsOneWidget);

      await tester.tap(find.text('Limpiar filtros'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Coca-Cola 600ml'), findsOneWidget);

      // 2. Hacer corte por categoría (exacto: 22 pza, nota opcional).
      await tester.tap(find.text('Por categoría'));
      await tester.pumpAndSettle();
      expect(find.text('Buscar categoría'), findsOneWidget);
      await tester.tap(find.text('Hacer corte'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Conteo manual (total) en pza'),
        '22',
      );
      await tester.pumpAndSettle();
      expect(find.text('Cuadra exacto'), findsOneWidget);

      await tester.tap(find.text('Guardar corte'));
      await tester.pumpAndSettle();
      expect(find.text('Cortes (2)'), findsOneWidget);

      // 3. En el segmento Cortes aparecen ambos y el menú abre el modal de exportación (Producto / Categoría / Ambos).
      await tester.tap(find.text('Cortes (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Producto'), findsOneWidget);
      expect(find.text('Categoría'), findsOneWidget);
      expect(find.text('Falta 2 pza'), findsOneWidget);
      expect(find.text('Cuadra exacto'), findsOneWidget);

      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Exportar PDF'));
      await tester.pumpAndSettle();

      expect(find.text('Cortes por producto'), findsOneWidget);
      expect(find.text('Cortes por categoría'), findsOneWidget);
      expect(find.text('Ambos (producto y categoría)'), findsOneWidget);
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
        'ReportsView sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final env = await _seedEnv();
          addTearDown(env.db.close);
          addTearDown(env.spCubit.close);
          addTearDown(env.catCubit.close);
          addTearDown(env.invCubit.close);
          addTearDown(env.repCubit.close);

          await tester.pumpWidget(_wrapApp(env));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
