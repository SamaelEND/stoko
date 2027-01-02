import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/utils/period_filter.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/features/expenses/domain/entities/expense.dart';
import 'package:stoko/features/expenses/domain/entities/expense_category.dart';
import 'package:stoko/features/expenses/domain/entities/expense_summary.dart';
import 'package:stoko/features/expenses/domain/repositories/expenses_repository.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_category_usecases.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_usecases.dart';
import 'package:stoko/features/expenses/presentation/cubit/expenses_cubit.dart';
import 'package:stoko/features/expenses/presentation/cubit/expenses_state.dart';

class _MockExpensesRepository extends Mock implements ExpensesRepository {}

void main() {
  late _MockExpensesRepository repository;
  late ExpensesCubit cubit;
  final fixedNow = DateTime.utc(2026, 3, 11, 15, 30);

  final sampleCategory = ExpenseCategory(
    id: '2',
    code: 'TRA-001',
    name: 'Transporte',
    description: 'Combustible y fletes',
    createdAt: DateTime.utc(2026, 1, 1),
  );
  final sampleExpense = Expense(
    id: '1',
    concept: 'Gasolina',
    amount: Money.parse('150.50'),
    categoryId: '2',
    categoryCode: 'TRA-001',
    categoryName: 'Transporte',
    servicePointId: '7',
    createdAt: DateTime.utc(2026, 3, 11, 15),
  );
  final sampleSummary = ExpenseSummary(
    totalAmount: Money.parse('150.50'),
    count: 1,
    byCategory: [
      ExpenseCategoryTotal(
        categoryId: '2',
        categoryName: 'Transporte',
        totalAmount: Money.parse('150.50'),
        count: 1,
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const ExpenseFilterParams(servicePointId: '1'));
    registerFallbackValue(
      CreateExpenseParams(
        concept: 'Fallback',
        amount: Money.parse('1'),
        categoryId: '1',
        servicePointId: '1',
        createdAt: DateTime(2026),
      ),
    );
    registerFallbackValue(
      UpdateExpenseParams(
        id: '1',
        concept: 'Fallback',
        amount: Money.parse('1'),
        categoryId: '1',
      ),
    );
    registerFallbackValue(const CreateExpenseCategoryParams(name: 'Fallback'));
    registerFallbackValue(
      const UpdateExpenseCategoryParams(
        id: '1',
        code: 'FAL-001',
        name: 'Fallback',
        isActive: true,
      ),
    );
  });

  setUp(() {
    repository = _MockExpensesRepository();
    cubit = ExpensesCubit(
      getExpenses: GetExpensesUseCase(repository),
      getExpenseSummary: GetExpenseSummaryUseCase(repository),
      createExpense: CreateExpenseUseCase(repository),
      updateExpense: UpdateExpenseUseCase(repository),
      deleteExpense: DeleteExpenseUseCase(repository),
      getExpenseCategories: GetExpenseCategoriesUseCase(repository),
      getExpenseCategoryCodes: GetExpenseCategoryCodesUseCase(repository),
      createExpenseCategory: CreateExpenseCategoryUseCase(repository),
      updateExpenseCategory: UpdateExpenseCategoryUseCase(repository),
      now: () => fixedNow,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  void stubHappyPath() {
    when(() => repository.getExpenseCategories())
        .thenAnswer((_) async => Success([sampleCategory]));
    when(() => repository.getExpenses(any()))
        .thenAnswer((_) async => Success([sampleExpense]));
    when(() => repository.getExpenseSummary(any()))
        .thenAnswer((_) async => Success(sampleSummary));
  }

  blocTest<ExpensesCubit, ExpensesState>(
    'loadForServicePoint carga con período mes actual y resumen',
    setUp: stubHappyPath,
    build: () => cubit,
    act: (c) => c.loadForServicePoint('7', timezoneId: 'America/Merida'),
    verify: (c) {
      expect(c.state.status, ExpensesStatus.loaded);
      expect(c.state.servicePointId, '7');
      expect(c.state.period.kind, PeriodFilterKind.thisMonth);
      expect(c.state.expenses, [sampleExpense]);
      expect(c.state.summary, sampleSummary);
      expect(c.state.categories, [sampleCategory]);

      final captured =
          verify(() => repository.getExpenses(captureAny())).captured.last
              as ExpenseFilterParams;
      expect(captured.servicePointId, '7');
      expect(captured.fromDate, DateTime.utc(2026, 3, 1, 6));
      expect(captured.toDate, DateTime.utc(2026, 4, 1, 5, 59, 59, 999));
      expect(captured.categoryIds, isEmpty);
      expect(captured.personIds, isEmpty);
      expect(captured.sessionIds, isEmpty);
      expect(captured.searchText, isNull);
    },
  );

  test(
    'setPeriod, filtros y búsqueda recargan con el filtro actualizado',
    () async {
      stubHappyPath();
      await cubit.loadForServicePoint('7', timezoneId: 'America/Merida');

      await cubit.setPeriod(const PeriodFilter.today());
      var captured =
          verify(() => repository.getExpenses(captureAny())).captured.last
              as ExpenseFilterParams;
      expect(captured.fromDate, DateTime.utc(2026, 3, 11, 6));
      expect(captured.toDate, DateTime.utc(2026, 3, 12, 5, 59, 59, 999));

      await cubit.setCategoryIds({'2'});
      await cubit.setPersonIds({'5'});
      await cubit.setSessionIds({'9'});
      await cubit.setSearchText('  gasolina  ');
      captured =
          verify(() => repository.getExpenses(captureAny())).captured.last
              as ExpenseFilterParams;
      expect(captured.categoryIds, {'2'});
      expect(captured.personIds, {'5'});
      expect(captured.sessionIds, {'9'});
      expect(captured.searchText, 'gasolina');
      expect(cubit.state.activeFilterCount, 4);

      await cubit.clearFilters();
      captured =
          verify(() => repository.getExpenses(captureAny())).captured.last
              as ExpenseFilterParams;
      expect(cubit.state.period.kind, PeriodFilterKind.thisMonth);
      expect(cubit.state.selectedCategoryIds, isEmpty);
      expect(cubit.state.selectedPersonIds, isEmpty);
      expect(cubit.state.selectedSessionIds, isEmpty);
      expect(cubit.state.searchText, '');
      expect(captured.fromDate, DateTime.utc(2026, 3, 1, 6));
    },
  );

  test(
    'createExpense exitoso recarga lista+resumen; fallo devuelve mensaje',
    () async {
      stubHappyPath();
      await cubit.loadForServicePoint('7');
      when(() => repository.createExpense(any()))
          .thenAnswer((_) async => Success(sampleExpense));

      final updated = await cubit.createExpense(
        CreateExpenseParams(
          concept: 'Gasolina',
          amount: Money.parse('150.50'),
          categoryId: '2',
          servicePointId: '7',
          createdAt: fixedNow,
        ),
      );
      expect(updated, isNull);
      expect(cubit.state.isSubmitting, isFalse);
      verify(() => repository.getExpenses(any())).called(2);

      when(() => repository.createExpense(any())).thenAnswer(
        (_) async => const FailureResult(
          ValidationFailure('El monto del gasto debe ser mayor a cero.'),
        ),
      );
      final error = await cubit.createExpense(
        CreateExpenseParams(
          concept: 'Gasolina',
          amount: Money.parse('1'),
          categoryId: '2',
          servicePointId: '7',
          createdAt: fixedNow,
        ),
      );
      expect(error, 'El monto del gasto debe ser mayor a cero.');
      expect(cubit.state.isSubmitting, isFalse);
    },
  );

  test('deleteExpense y CRUD de categorías actualizan estado', () async {
    stubHappyPath();
    await cubit.loadForServicePoint('7');
    when(() => repository.deleteExpense('1'))
        .thenAnswer((_) async => const Success(null));
    expect(await cubit.deleteExpense('1'), isNull);

    when(() => repository.createExpenseCategory(any()))
        .thenAnswer((_) async => Success(sampleCategory));
    when(() => repository.getExpenseCategories())
        .thenAnswer((_) async => Success([sampleCategory]));
    expect(
      await cubit.createCategory(
        const CreateExpenseCategoryParams(name: 'Transporte'),
      ),
      isNull,
    );

    when(() => repository.updateExpenseCategory(any())).thenAnswer(
      (_) async => Success(sampleCategory.copyWith(isActive: false)),
    );
    expect(await cubit.toggleCategoryActive(sampleCategory), isNull);
    final toggled =
        verify(() => repository.updateExpenseCategory(captureAny()))
                .captured
                .single
            as UpdateExpenseCategoryParams;
    expect(toggled.description, 'Combustible y fletes');
    expect(toggled.isActive, isFalse);
  });

  test(
    'loadForServicePoint(null) carga categorías globales y no consulta gastos',
    () async {
      when(() => repository.getExpenseCategories())
          .thenAnswer((_) async => Success([sampleCategory]));

      await cubit.loadForServicePoint(null);

      expect(cubit.state.status, ExpensesStatus.loaded);
      expect(cubit.state.servicePointId, isNull);
      expect(cubit.state.categories, [sampleCategory]);
      expect(cubit.state.expenses, isEmpty);
      verifyNever(() => repository.getExpenses(any()));
      verifyNever(() => repository.getExpenseSummary(any()));
    },
  );

  test('reload sin punto activo reintenta categorías globales', () async {
    var shouldFail = true;
    when(() => repository.getExpenseCategories()).thenAnswer((_) async {
      if (shouldFail) {
        return const FailureResult(DatabaseFailure('Error SQLite'));
      }
      return Success([sampleCategory]);
    });

    await cubit.loadForServicePoint(null);
    expect(cubit.state.status, ExpensesStatus.failure);

    shouldFail = false;
    await cubit.reload();
    expect(cubit.state.status, ExpensesStatus.loaded);
    expect(cubit.state.categories, [sampleCategory]);
    verifyNever(() => repository.getExpenses(any()));
  });

  test('loadForServicePoint emite failure cuando falla la consulta', () async {
    when(() => repository.getExpenseCategories())
        .thenAnswer((_) async => Success([sampleCategory]));
    when(() => repository.getExpenses(any())).thenAnswer(
      (_) async => const FailureResult(DatabaseFailure('Error SQLite')),
    );
    when(() => repository.getExpenseSummary(any()))
        .thenAnswer((_) async => Success(sampleSummary));

    await cubit.loadForServicePoint('7');
    expect(cubit.state.status, ExpensesStatus.failure);
    expect(cubit.state.errorMessage, 'Error SQLite');
  });
}
