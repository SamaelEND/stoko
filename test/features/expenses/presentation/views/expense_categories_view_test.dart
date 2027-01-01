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
