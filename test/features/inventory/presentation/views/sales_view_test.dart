import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/catalogs/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/catalogs/domain/usecases/category_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/person_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/product_usecases.dart';
import 'package:stoko/features/catalogs/presentation/cubit/catalogs_cubit.dart';
import 'package:stoko/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/inventory_item.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/inventory_cubit.dart';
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
_seedEnv() async {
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
    getProducts: GetProductsUseCase(catRepo),
    createProduct: CreateProductUseCase(catRepo),
    updateProduct: UpdateProductUseCase(catRepo),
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
    voidMovement: VoidMovementUseCase(invRepo),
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
  await catCubit.createProduct(
    CreateProductParams(
      categoryId: catCubit.state.categories.first.id,
      name: 'Coca-Cola 600ml',
      baseUnit: 'pza',
    ),
  );
  await spCubit.createServicePoint(
    CreateServicePointParams(
      name: 'Feria Sábado',
      startDate: DateTime(2026, 12, 10),
    ),
  );
  await invCubit.registerMovement(
    RegisterMovementRequest(
      servicePointId: spCubit.state.activePoint!.id,
      product: catCubit.state.products.first,
      type: MovementType.purchase,
      zone: StockZone.sales,
      inputQuantity: Quantity.fromInt(20),
      createdAt: DateTime(2026, 12, 10, 9),
    ),
  );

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
      ],
      child: SalesView(onGoToServicePoints: () {}, onGoToCatalog: () {}),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'permite buscar producto en dropdown, registrar venta y verla listada debajo',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.invCubit.close);
      addTearDown(env.reportsCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          spCubit: env.spCubit,
          catCubit: env.catCubit,
          invCubit: env.invCubit,
          reportsCubit: env.reportsCubit,
        ),
      );
      await tester.pumpAndSettle();

      // Sin sesión abierta no se muestran ventas y aparece el botón "Iniciar sesión" en el cuerpo.
      expect(find.text('Sin sesión activa'), findsOneWidget);
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.widgetWithText(FilledButton, 'Iniciar sesión'),
        ),
      );
      await tester.pumpAndSettle();

      // Con sesión activa, por defecto la lista de ventas está oculta hasta presionar el botón.
      expect(find.text('Lista de ventas oculta'), findsOneWidget);
      expect(find.text('Mostrar ventas'), findsOneWidget);

      await tester.tap(find.text('Nueva venta').first);
      await tester.pumpAndSettle();

      // Abrir el DropdownMenu con buscador y elegir Coca-Cola 600ml (mostrado con su SKU COCA-001).
      await tester.tap(find.byType(DropdownMenu<InventoryItem>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('COCA-001 · Coca-Cola 600ml').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Cantidad en pza'),
        '3',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Monto total (opcional)'),
        '90.00',
      );
      await tester.ensureVisible(find.text('Registrar venta'));
      await tester.tap(find.text('Registrar venta'));
      await tester.pumpAndSettle();

      // Sigue oculta hasta presionar "Mostrar ventas".
      expect(find.text('Coca-Cola 600ml'), findsNothing);
      await tester.tap(find.text('Mostrar ventas'));
      await tester.pumpAndSettle();

      // La venta registrada aparece listada debajo con cantidad, cliente y monto.
      expect(find.text('Coca-Cola 600ml'), findsOneWidget);
      expect(find.text('3 pza'), findsOneWidget);
      expect(find.textContaining('90.00'), findsWidgets);

      // Abrir anulación: debe mostrar chips 1, 2, 3 y permitir anular parcialmente 1 pieza.
      await tester.tap(find.byTooltip('Anular venta'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ChoiceChip, '1'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, '2'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, '3'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, '1'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Razón de anulación'),
        'Devolución de 1 pieza',
      );
      await tester.tap(find.text('Anular parcial'));
      await tester.pumpAndSettle();

      // Confirma el diálogo obligatorio de seguridad.
      expect(find.text('Confirmar anulación'), findsWidgets);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Confirmar anulación'),
      );
      await tester.pumpAndSettle();

      // La venta vigente queda con 2 pza y en bitácora aparece el registro anulado de 1 pza.
      expect(find.text('2 pza'), findsOneWidget);
      final voidedLog = env.reportsCubit.state.movementLog
          .where((e) => e.movement.isVoided)
          .toList();
      expect(voidedLog.length, 1);
      expect(voidedLog.first.movement.quantity, Quantity.fromInt(1));
      expect(voidedLog.first.movement.note, contains('Anulación parcial'));

      // La preferencia de "Mostrar ventas" persiste en SharedPreferences al reabrir la vista.
      final prefsAfterShow = await SharedPreferences.getInstance();
      expect(prefsAfterShow.getBool('stoko_show_sales_list'), isTrue);

      // Puede volver a ocultarse desde el menú de tres puntitos en el header y persiste.
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ocultar ventas'));
      await tester.pumpAndSettle();
      expect(find.text('Lista de ventas oculta'), findsOneWidget);
      expect(find.text('Coca-Cola 600ml'), findsNothing);
      expect(prefsAfterShow.getBool('stoko_show_sales_list'), isFalse);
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
          addTearDown(env.db.close);
          addTearDown(env.spCubit.close);
          addTearDown(env.catCubit.close);
          addTearDown(env.invCubit.close);
          addTearDown(env.reportsCubit.close);

          await tester.pumpWidget(
            _buildTestApp(
              spCubit: env.spCubit,
              catCubit: env.catCubit,
              invCubit: env.invCubit,
              reportsCubit: env.reportsCubit,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
