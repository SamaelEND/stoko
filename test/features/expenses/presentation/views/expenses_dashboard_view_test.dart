import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/presentation/popovers/app_filter_panel_components.dart';
import 'package:stoko/core/presentation/sheets/app_detail_sheet.dart';
import 'package:stoko/core/presentation/widgets/app_data_table_card.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stoko/features/people/domain/usecases/person_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/package_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/product_usecases.dart';
import 'package:stoko/features/inventory/presentation/cubit/catalogs_cubit.dart';
import 'package:stoko/features/expenses/data/repositories/expenses_repository_impl.dart';
import 'package:stoko/features/expenses/domain/entities/expense_category.dart';
import 'package:stoko/features/expenses/domain/repositories/expenses_repository.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_category_usecases.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_usecases.dart';
import 'package:stoko/features/expenses/presentation/cubit/expenses_cubit.dart';
import 'package:stoko/features/expenses/presentation/views/expenses_dashboard_view.dart';
import 'package:stoko/features/expenses/presentation/widgets/expenses/expense_cards.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_cubit.dart';

Widget _buildTestApp({
  required ServicePointsCubit servicePointsCubit,
  required CatalogsCubit catalogsCubit,
  required ExpensesCubit expensesCubit,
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
        BlocProvider<ExpensesCubit>.value(value: expensesCubit),
      ],
      child: ExpensesDashboardView(
        onGoToServicePoints: () {},
        onGoToCategories: () {},
      ),
    ),
  );
}

Future<
  ({
    AppDatabase db,
    ExpensesRepository expenseRepo,
    ServicePointsCubit spCubit,
    CatalogsCubit catCubit,
    ExpensesCubit expCubit,
  })
>
_seedEnv({bool withExpense = true}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final catRepo = CatalogsRepositoryImpl(db.catalogsDao);
  final spRepo = ServicePointsRepositoryImpl(
    servicePointsDao: db.servicePointsDao,
    catalogsDao: db.catalogsDao,
  );
  final expenseRepo = ExpensesRepositoryImpl(db.expensesDao);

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
  final expCubit = ExpensesCubit(
    getExpenses: GetExpensesUseCase(expenseRepo),
    getExpenseSummary: GetExpenseSummaryUseCase(expenseRepo),
    createExpense: CreateExpenseUseCase(expenseRepo),
    updateExpense: UpdateExpenseUseCase(expenseRepo),
    deleteExpense: DeleteExpenseUseCase(expenseRepo),
    getExpenseCategories: GetExpenseCategoriesUseCase(expenseRepo),
    getExpenseCategoryCodes: GetExpenseCategoryCodesUseCase(expenseRepo),
    createExpenseCategory: CreateExpenseCategoryUseCase(expenseRepo),
    updateExpenseCategory: UpdateExpenseCategoryUseCase(expenseRepo),
    getWorkSessions: GetWorkSessionsUseCase(spRepo),
    getWorkShifts: GetWorkShiftsUseCase(spRepo),
  );

  await catCubit.createPerson(const CreatePersonParams(name: 'Pedro'));
  await spCubit.createServicePoint(
    CreateServicePointParams(
      name: 'Feria Sábado',
      startDate: DateTime(2026, 12, 10),
    ),
  );

  if (withExpense) {
    final categoriesResult = await expenseRepo.getExpenseCategories();
    final categoriesList =
        (categoriesResult as Success<List<ExpenseCategory>>).value;
    final insumos = categoriesList.firstWhere(
      (ExpenseCategory c) => c.code == 'INS-001',
      orElse: () => categoriesList.first,
    );
    await expenseRepo.createExpense(
      CreateExpenseParams(
        concept: 'Gasolina ruta',
        amount: Money.parse('150.50'),
        categoryId: insumos.id,
        servicePointId: spCubit.state.servicePoints.first.id,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  return (
    db: db,
    expenseRepo: expenseRepo,
    spCubit: spCubit,
    catCubit: catCubit,
    expCubit: expCubit,
  );
}

void main() {
  testWidgets('escritorio muestra tabla, resumen del mes y detalle del gasto', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final env = await _seedEnv();
    addTearDown(env.db.close);
    addTearDown(env.spCubit.close);
    addTearDown(env.catCubit.close);
    addTearDown(env.expCubit.close);

    await tester.pumpWidget(
      _buildTestApp(
        servicePointsCubit: env.spCubit,
        catalogsCubit: env.catCubit,
        expensesCubit: env.expCubit,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppDataTableCard), findsOneWidget);
    expect(find.byType(ExpenseCard), findsNothing);
    expect(find.text('Gasolina ruta'), findsOneWidget);
    expect(find.textContaining('Total · Este mes'), findsOneWidget);
    expect(find.text('\$150.50'), findsWidgets);
    expect(find.text('1 gasto'), findsWidgets);

    await tester.tap(find.text('Gasolina ruta'));
    await tester.pumpAndSettle();
    expect(find.byType(AppDetailLayout), findsOneWidget);
    expect(find.text('Gasolina ruta'), findsWidgets);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
  });

  testWidgets(
    'escritorio despliega el panel de filtros y permite filtrar sin excepciones',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.expCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          servicePointsCubit: env.spCubit,
          catalogsCubit: env.catCubit,
          expensesCubit: env.expCubit,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filtros'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final panel = find.byType(AppFilterPanelFrame);
      expect(panel, findsOneWidget);
      expect(find.text('Período'), findsOneWidget);
      expect(find.text('Hoy'), findsOneWidget);
      expect(find.text('Semana'), findsOneWidget);
      expect(find.text('Persona (gastó)'), findsOneWidget);
      final pedroRow = find.descendant(of: panel, matching: find.text('Pedro'));
      expect(pedroRow, findsOneWidget);

      // Cambiar el período a "Hoy" recarga la lista sin cerrar ni fallar.
      await tester.tap(find.text('Hoy'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Listo'), findsOneWidget);

      // Marcar persona y categoría no debe lanzar excepciones de layout.
      await tester.ensureVisible(pedroRow);
      await tester.pumpAndSettle();
      await tester.tap(pedroRow);
      await tester.pumpAndSettle();
      final serviciosRow = find.descendant(
        of: panel,
        matching: find.text('Servicios'),
      );
      await tester.ensureVisible(serviciosRow);
      await tester.pumpAndSettle();
      await tester.tap(serviciosRow);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // "Limpiar todo" vuelve al período mes actual y limpia filtros.
      await tester.ensureVisible(find.text('Limpiar todo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Limpiar todo'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(env.expCubit.state.selectedPersonIds, isEmpty);
      expect(env.expCubit.state.selectedCategoryIds, isEmpty);
    },
  );

  testWidgets(
    'móvil despliega el panel de filtros en BottomSheet sin excepciones',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.expCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          servicePointsCubit: env.spCubit,
          catalogsCubit: env.catCubit,
          expensesCubit: env.expCubit,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filtros'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final sheetPanel = find.byType(AppFilterPanelFrame);
      expect(
        find.descendant(of: sheetPanel, matching: find.text('Filtros')),
        findsOneWidget,
      );
      expect(find.text('Período'), findsOneWidget);
      expect(find.text('Persona (gastó)'), findsOneWidget);

      // Tocar una categoría en el BottomSheet debe marcarla al instante sin cerrar el sheet.
      final serviciosCheck = find.descendant(
        of: sheetPanel,
        matching: find.text('Servicios'),
      );
      await tester.ensureVisible(serviciosCheck);
      await tester.pumpAndSettle();
      await tester.tap(serviciosCheck);
      await tester.pumpAndSettle();
      final checkRow = tester.widget<AppFilterCheckRow>(
        find.ancestor(
          of: serviciosCheck,
          matching: find.byType(AppFilterCheckRow),
        ),
      );
      expect(checkRow.checked, isTrue);

      await tester.tap(find.text('Mes'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'móvil muestra cards, resumen y permite registrar un gasto desde el FAB',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv(withExpense: false);
      addTearDown(env.db.close);
      addTearDown(env.spCubit.close);
      addTearDown(env.catCubit.close);
      addTearDown(env.expCubit.close);

      await tester.pumpWidget(
        _buildTestApp(
          servicePointsCubit: env.spCubit,
          catalogsCubit: env.catCubit,
          expensesCubit: env.expCubit,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExpenseCard), findsNothing);
      expect(find.byType(AppDataTableCard), findsNothing);
      expect(find.textContaining('Total · Este mes'), findsOneWidget);
      expect(find.text('Registrar gasto'), findsOneWidget);

      await tester.tap(find.byTooltip('Nuevo gasto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nuevo gasto').last);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Nuevo gasto'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Papelería');
      await tester.enterText(find.byType(TextFormField).at(1), '85.50');
      await tester.pumpAndSettle();

      // Selecciona la categoría semilla "Servicios" en el dropdown (TextField #3).
      final sheetFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      await tester.tap(sheetFields.at(2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Servicios').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Renta, luz, agua, internet y servicios contratados.'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Registrar gasto').last);
      await tester.tap(find.text('Registrar gasto').last);
      await tester.pumpAndSettle();

      expect(find.text('Gasto registrado.'), findsOneWidget);
      expect(find.text('Papelería'), findsOneWidget);
      expect(find.text('\$85.50'), findsWidgets);
      expect(find.text('1 gasto'), findsWidgets);

      // Deja expirar el temporizador de la notificación toast antes de cerrar.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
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
        'ExpensesDashboardView sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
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
          addTearDown(env.expCubit.close);

          await tester.pumpWidget(
            _buildTestApp(
              servicePointsCubit: env.spCubit,
              catalogsCubit: env.catCubit,
              expensesCubit: env.expCubit,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
