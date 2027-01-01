import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/features/expenses/data/repositories/expenses_repository_impl.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_category_usecases.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_usecases.dart';
import 'package:stoko/features/expenses/presentation/cubit/expenses_cubit.dart';
import 'package:stoko/features/expenses/presentation/views/expense_categories_view.dart';
import 'package:stoko/features/expenses/presentation/views/expenses_hub_view.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/usecases/service_point_usecases.dart';
import 'package:stoko/features/service_points/presentation/cubit/service_points_cubit.dart';

Future<({AppDatabase db, ExpensesCubit cubit})> _seedEnv() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final repo = ExpensesRepositoryImpl(db.expensesDao);
  final cubit = ExpensesCubit(
    getExpenses: GetExpensesUseCase(repo),
    getExpenseSummary: GetExpenseSummaryUseCase(repo),
    createExpense: CreateExpenseUseCase(repo),
    updateExpense: UpdateExpenseUseCase(repo),
    deleteExpense: DeleteExpenseUseCase(repo),
    getExpenseCategories: GetExpenseCategoriesUseCase(repo),
    getExpenseCategoryCodes: GetExpenseCategoryCodesUseCase(repo),
    createExpenseCategory: CreateExpenseCategoryUseCase(repo),
    updateExpenseCategory: UpdateExpenseCategoryUseCase(repo),
  );
  await cubit.loadForServicePoint(1);
  return (db: db, cubit: cubit);
}

Widget _buildTestApp(ExpensesCubit cubit) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    home: BlocProvider<ExpensesCubit>.value(
      value: cubit,
      child: const ExpenseCategoriesView(),
    ),
  );
}

void main() {
  testWidgets(
    'escritorio muestra la descripción de cada categoría y permite buscarla',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.cubit.close);

      await tester.pumpWidget(_buildTestApp(env.cubit));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text(
          'Combustible, fletes, estacionamiento y viáticos de traslado.',
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).first, 'combustible');
      await tester.pumpAndSettle();
      expect(find.text('Transporte'), findsOneWidget);
      expect(find.text('Insumos'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'sin punto de servicio activo muestra las categorías globales sin quedarse cargando',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final expensesRepo = ExpensesRepositoryImpl(db.expensesDao);
      final expensesCubit = ExpensesCubit(
        getExpenses: GetExpensesUseCase(expensesRepo),
        getExpenseSummary: GetExpenseSummaryUseCase(expensesRepo),
        createExpense: CreateExpenseUseCase(expensesRepo),
        updateExpense: UpdateExpenseUseCase(expensesRepo),
        deleteExpense: DeleteExpenseUseCase(expensesRepo),
        getExpenseCategories: GetExpenseCategoriesUseCase(expensesRepo),
        getExpenseCategoryCodes: GetExpenseCategoryCodesUseCase(expensesRepo),
        createExpenseCategory: CreateExpenseCategoryUseCase(expensesRepo),
        updateExpenseCategory: UpdateExpenseCategoryUseCase(expensesRepo),
      );
      addTearDown(expensesCubit.close);
      final servicePointsRepo = ServicePointsRepositoryImpl(
        servicePointsDao: db.servicePointsDao,
        catalogsDao: db.catalogsDao,
      );
      final servicePointsCubit = ServicePointsCubit(
        getServicePoints: GetServicePointsUseCase(servicePointsRepo),
        getCarryOverCandidates: GetCarryOverCandidatesUseCase(
          servicePointsRepo,
        ),
        createServicePoint: CreateServicePointUseCase(servicePointsRepo),
        closeServicePoint: CloseServicePointUseCase(servicePointsRepo),
        getActiveServicePointId: GetActiveServicePointIdUseCase(
          servicePointsRepo,
        ),
        setActiveServicePointId: SetActiveServicePointIdUseCase(
          servicePointsRepo,
        ),
      );
      addTearDown(servicePointsCubit.close);
      await servicePointsCubit.loadAll();
      expect(servicePointsCubit.state.activePoint, isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ServicePointsCubit>.value(value: servicePointsCubit),
              BlocProvider<ExpensesCubit>.value(value: expensesCubit),
            ],
            child: ExpensesHubView(
              initialSection: ExpenseSection.categories,
              onGoToServicePoints: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Insumos'), findsOneWidget);
      expect(find.text('Transporte'), findsOneWidget);
    },
  );

  testWidgets(
    'móvil crea una categoría con descripción y la muestra en la card',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final env = await _seedEnv();
      addTearDown(env.db.close);
      addTearDown(env.cubit.close);

      await tester.pumpWidget(_buildTestApp(env.cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Nueva categoría'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Nueva categoría de gasto'), findsOneWidget);

      // Campos: 0 nombre, 1 descripción, 2 código.
      await tester.enterText(find.byType(TextFormField).at(0), 'Mantenimiento');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Equipos y refacciones',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Crear categoría').last);
      await tester.tap(find.text('Crear categoría').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final created = env.cubit.state.categories.firstWhere(
        (c) => c.name == 'Mantenimiento',
      );
      expect(created.description, 'Equipos y refacciones');
      await tester.enterText(find.byType(TextField).first, 'mantenimiento');
      await tester.pumpAndSettle();
      expect(find.text('Equipos y refacciones'), findsOneWidget);

      // Deja expirar el temporizador de la notificación toast antes de cerrar.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );
}
