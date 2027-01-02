import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/features/expenses/domain/entities/expense.dart';
import 'package:stoko/features/expenses/domain/entities/expense_category.dart';
import 'package:stoko/features/expenses/domain/entities/expense_summary.dart';
import 'package:stoko/features/expenses/domain/repositories/expenses_repository.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_category_usecases.dart';
import 'package:stoko/features/expenses/domain/usecases/expense_usecases.dart';

class _MockExpensesRepository extends Mock implements ExpensesRepository {}

void main() {
  late _MockExpensesRepository repository;

  final sampleExpense = Expense(
    id: '1',
    concept: 'Gasolina',
    amount: Money.parse('150.50'),
    categoryId: '2',
    categoryCode: 'TRA-001',
    categoryName: 'Transporte',
    servicePointId: '3',
    createdAt: DateTime.utc(2026, 3, 11, 15),
  );

  setUpAll(() {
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
    registerFallbackValue(const ExpenseFilterParams(servicePointId: '1'));
  });

  setUp(() {
    repository = _MockExpensesRepository();
  });

  group('CreateExpenseUseCase', () {
    test(
      'rechaza concepto vacío, monto no positivo y referencias inválidas',
      () async {
        final useCase = CreateExpenseUseCase(repository);

        final emptyConcept = await useCase(
          CreateExpenseParams(
            concept: '   ',
            amount: Money.parse('10'),
            categoryId: '1',
            servicePointId: '1',
            createdAt: DateTime.utc(2026),
          ),
        );
        expect(emptyConcept, isA<FailureResult<Expense>>());
        expect(
          (emptyConcept as FailureResult).failure,
          isA<ValidationFailure>(),
        );

        final zeroAmount = await useCase(
          CreateExpenseParams(
            concept: 'Gasolina',
            amount: Money.parse('0'),
            categoryId: '1',
            servicePointId: '1',
            createdAt: DateTime.utc(2026),
          ),
        );
        expect(zeroAmount, isA<FailureResult<Expense>>());

        final invalidCategory = await useCase(
          CreateExpenseParams(
            concept: 'Gasolina',
            amount: Money.parse('10'),
            categoryId: '',
            servicePointId: '1',
            createdAt: DateTime.utc(2026),
          ),
        );
        expect(invalidCategory, isA<FailureResult<Expense>>());

        final invalidPoint = await useCase(
          CreateExpenseParams(
            concept: 'Gasolina',
            amount: Money.parse('10'),
            categoryId: '1',
            servicePointId: '',
            createdAt: DateTime.utc(2026),
          ),
        );
        expect(invalidPoint, isA<FailureResult<Expense>>());

        verifyNever(() => repository.createExpense(any()));
      },
    );

    test('recorta concepto/nota y delega al repositorio', () async {
      final useCase = CreateExpenseUseCase(repository);
      when(() => repository.createExpense(any()))
          .thenAnswer((_) async => Success(sampleExpense));

      final result = await useCase(
        CreateExpenseParams(
          concept: '  Gasolina  ',
          amount: Money.parse('150.50'),
          categoryId: '2',
          servicePointId: '3',
          note: '   ',
          createdAt: DateTime.utc(2026, 3, 11, 15),
        ),
      );

      expect(result, isA<Success<Expense>>());
      final captured =
          verify(() => repository.createExpense(captureAny())).captured.single
              as CreateExpenseParams;
      expect(captured.concept, 'Gasolina');
      expect(captured.note, isNull);
      expect(captured.amount, Money.parse('150.50'));
    });
  });

  group('UpdateExpenseUseCase', () {
    test('valida id y monto antes de delegar', () async {
      final useCase = UpdateExpenseUseCase(repository);

      final invalidId = await useCase(
        UpdateExpenseParams(
          id: '',
          concept: 'Gasolina',
          amount: Money.parse('10'),
          categoryId: '1',
        ),
      );
      expect(invalidId, isA<FailureResult<Expense>>());

      final negative = await useCase(
        UpdateExpenseParams(
          id: '1',
          concept: 'Gasolina',
          amount: Money.parse('-5'),
          categoryId: '1',
        ),
      );
      expect(negative, isA<FailureResult<Expense>>());
      verifyNever(() => repository.updateExpense(any()));
    });

    test('normaliza y delega la edición', () async {
      final useCase = UpdateExpenseUseCase(repository);
      when(() => repository.updateExpense(any()))
          .thenAnswer((_) async => Success(sampleExpense));

      final result = await useCase(
        UpdateExpenseParams(
          id: '1',
          concept: '  Gasolina  ',
          amount: Money.parse('150.50'),
          categoryId: '2',
          note: '  Ruta  ',
        ),
      );
      expect(result, isA<Success<Expense>>());
      final captured =
          verify(() => repository.updateExpense(captureAny())).captured.single
              as UpdateExpenseParams;
      expect(captured.concept, 'Gasolina');
      expect(captured.note, 'Ruta');
    });
  });

  test('DeleteExpenseUseCase rechaza id inválido y delega válido', () async {
    final useCase = DeleteExpenseUseCase(repository);

    expect(await useCase(''), isA<FailureResult<void>>());
    verifyNever(() => repository.deleteExpense(any()));

    when(() => repository.deleteExpense('5'))
        .thenAnswer((_) async => const Success(null));
    expect(await useCase('5'), isA<Success<void>>());
  });

  test('GetExpensesUseCase y GetExpenseSummaryUseCase validan punto', () async {
    final expensesUseCase = GetExpensesUseCase(repository);
    final summaryUseCase = GetExpenseSummaryUseCase(repository);

    expect(
      await expensesUseCase(const ExpenseFilterParams(servicePointId: '')),
      isA<FailureResult<List<Expense>>>(),
    );
    expect(
      await summaryUseCase(const ExpenseFilterParams(servicePointId: '')),
      isA<FailureResult<ExpenseSummary>>(),
    );
    verifyNever(() => repository.getExpenses(any()));
    verifyNever(() => repository.getExpenseSummary(any()));

    when(() => repository.getExpenses(any()))
        .thenAnswer((_) async => Success([sampleExpense]));
    when(() => repository.getExpenseSummary(any())).thenAnswer(
      (_) async =>
          Success(ExpenseSummary(totalAmount: Money.parse('150.50'), count: 1)),
    );

    expect(
      await expensesUseCase(const ExpenseFilterParams(servicePointId: '1')),
      isA<Success<List<Expense>>>(),
    );
    expect(
      await summaryUseCase(const ExpenseFilterParams(servicePointId: '1')),
      isA<Success<ExpenseSummary>>(),
    );
  });

  group('ExpenseCategoryUseCases', () {
    test('normaliza nombre a Title Case y recorta código', () async {
      final useCase = CreateExpenseCategoryUseCase(repository);
      when(() => repository.createExpenseCategory(any())).thenAnswer(
        (_) async => Success(
          ExpenseCategory(
            id: '1',
            code: 'MAN-001',
            name: 'Mantenimiento General',
            createdAt: DateTime.utc(2026),
          ),
        ),
      );

      await useCase(
        const CreateExpenseCategoryParams(
          name: 'mantenimiento general',
          code: ' man-001 ',
          description: '  equipos   y refacciones  ',
        ),
      );

      final captured =
          verify(() => repository.createExpenseCategory(captureAny()))
                  .captured
                  .single
              as CreateExpenseCategoryParams;
      expect(captured.name, 'Mantenimiento General');
      expect(captured.code, 'MAN-001');
      expect(captured.description, 'equipos y refacciones');
    });

    test(
      'descripción vacía queda null y más de 120 caracteres falla',
      () async {
        final createUseCase = CreateExpenseCategoryUseCase(repository);
        when(() => repository.createExpenseCategory(any())).thenAnswer(
          (_) async => Success(
            ExpenseCategory(
              id: '1',
              code: 'MAN-001',
              name: 'Mantenimiento',
              createdAt: DateTime.utc(2026),
            ),
          ),
        );

        await createUseCase(
          const CreateExpenseCategoryParams(
            name: 'Mantenimiento',
            description: '   ',
            code: 'MAN-001',
          ),
        );
        final captured =
            verify(() => repository.createExpenseCategory(captureAny()))
                    .captured
                    .single
                as CreateExpenseCategoryParams;
        expect(captured.description, isNull);

        clearInteractions(repository);
        expect(
          await createUseCase(
            CreateExpenseCategoryParams(
              name: 'Mantenimiento',
              code: 'MAN-001',
              description: 'a' * 121,
            ),
          ),
          isA<FailureResult<ExpenseCategory>>(),
        );
        verifyNever(() => repository.createExpenseCategory(any()));
      },
    );

    test('rechaza nombre vacío y código vacío al actualizar', () async {
      final createUseCase = CreateExpenseCategoryUseCase(repository);
      final updateUseCase = UpdateExpenseCategoryUseCase(repository);

      expect(
        await createUseCase(const CreateExpenseCategoryParams(name: '   ')),
        isA<FailureResult<ExpenseCategory>>(),
      );
      expect(
        await updateUseCase(
          const UpdateExpenseCategoryParams(
            id: '1',
            code: '  ',
            name: 'Insumos',
            isActive: true,
          ),
        ),
        isA<FailureResult<ExpenseCategory>>(),
      );
      verifyNever(() => repository.createExpenseCategory(any()));
      verifyNever(() => repository.updateExpenseCategory(any()));
    });
  });
}
