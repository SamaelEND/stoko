import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/features/expenses/data/repositories/expenses_repository_impl.dart';
import 'package:stoko/features/expenses/domain/entities/expense.dart';
import 'package:stoko/features/expenses/domain/entities/expense_category.dart';
import 'package:stoko/features/expenses/domain/entities/expense_summary.dart';
import 'package:stoko/features/expenses/domain/repositories/expenses_repository.dart';

void main() {
  late AppDatabase db;
  late ExpensesRepositoryImpl repository;
  late String pointId;
  late String personId;
  late String categoryId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ExpensesRepositoryImpl(db.expensesDao);

    final person = await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Pedro'),
    );
    personId = person.id;
    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Punto 1',
        startDate: DateTime(2026, 12, 1, 8),
      ),
    );
    pointId = point.id;
    final createdCat = await repository.createExpenseCategory(
      const CreateExpenseCategoryParams(name: 'Insumos', code: 'INS-001'),
    );
    categoryId = (createdCat as Success<ExpenseCategory>).value.id;
  });

  tearDown(() async {
    await db.close();
  });

  group('ExpensesRepositoryImpl — categorías', () {
    test('crea categoría con código autogenerado a partir del nombre', () async {
      final result = await repository.createExpenseCategory(
        const CreateExpenseCategoryParams(
          name: 'Mantenimiento',
          description: 'Equipos y refacciones',
        ),
      );
      final created = (result as Success<ExpenseCategory>).value;
      // El incremental es global: las semillas usan el sufijo 001 → sigue 002.
      expect(created.code, 'MAN-002');
      expect(created.name, 'Mantenimiento');
      expect(created.description, 'Equipos y refacciones');
      expect(created.isActive, isTrue);
      expect(created.createdAt, isNotNull);
    });

    test('rechaza nombre duplicado y código duplicado', () async {
      final duplicateName = await repository.createExpenseCategory(
        const CreateExpenseCategoryParams(name: 'Servicios'),
      );
      expect(duplicateName, isA<FailureResult<ExpenseCategory>>());

      final duplicateCode = await repository.createExpenseCategory(
        const CreateExpenseCategoryParams(name: 'Nueva', code: 'SER-001'),
      );
      expect(duplicateCode, isA<FailureResult<ExpenseCategory>>());
    });

    test('actualiza categoría y devuelve NotFound si no existe', () async {
      final updated = await repository.updateExpenseCategory(
        UpdateExpenseCategoryParams(
          id: categoryId,
          code: 'INS-001',
          name: 'Insumos',
          description: 'Materiales de operación',
          isActive: false,
        ),
      );
      final updatedCategory = (updated as Success<ExpenseCategory>).value;
      expect(updatedCategory.isActive, isFalse);
      expect(updatedCategory.description, 'Materiales de operación');

      final missing = await repository.updateExpenseCategory(
        const UpdateExpenseCategoryParams(
          id: '999',
          code: 'XXX-001',
          name: 'X',
          isActive: true,
        ),
      );
      expect(missing, isA<FailureResult<ExpenseCategory>>());
    });
  });

  group('ExpensesRepositoryImpl — gastos', () {
    test(
      'crea gasto con monto en centavos y devuelve entidad con nombres',
      () async {
        final result = await repository.createExpense(
          CreateExpenseParams(
            concept: 'Gasolina',
            amount: Money.parse('150.50'),
            categoryId: categoryId,
            servicePointId: pointId,
            personId: personId,
            createdAt: DateTime.utc(2026, 3, 11, 15),
          ),
        );
        final expense = (result as Success<Expense>).value;
        expect(expense.amount, Money.parse('150.50'));
        expect(expense.categoryName, 'Insumos');
        expect(expense.personName, 'Pedro');
        expect(expense.sessionId, isNull);
      },
    );

    test('rechaza gasto en punto cerrado o categoria inexistente', () async {
      await db.servicePointsDao.closeServicePoint(
        CloseServicePointDaoParams(
          id: pointId,
          endDate: DateTime.utc(2026, 3, 12),
        ),
      );
      final closedPoint = await repository.createExpense(
        CreateExpenseParams(
          concept: 'Tarde',
          amount: Money.parse('10'),
          categoryId: categoryId,
          servicePointId: pointId,
          createdAt: DateTime.utc(2026, 3, 11),
        ),
      );
      expect(closedPoint, isA<FailureResult<Expense>>());

      final missingCategory = await repository.createExpense(
        CreateExpenseParams(
          concept: 'Sin categoría',
          amount: Money.parse('10'),
          categoryId: '999',
          servicePointId: pointId,
          createdAt: DateTime.utc(2026, 3, 11),
        ),
      );
      expect(missingCategory, isA<FailureResult<Expense>>());
    });

    test('consulta, resume, actualiza y elimina gastos', () async {
      final first = await repository.createExpense(
        CreateExpenseParams(
          concept: 'Insumos A',
          amount: Money.parse('100'),
          categoryId: categoryId,
          servicePointId: pointId,
          createdAt: DateTime.utc(2026, 3, 11, 15),
        ),
      );
      final expense = (first as Success<Expense>).value;
      await repository.createExpense(
        CreateExpenseParams(
          concept: 'Insumos B',
          amount: Money.parse('50.25'),
          categoryId: categoryId,
          servicePointId: pointId,
          createdAt: DateTime.utc(2026, 3, 11, 16),
        ),
      );

      final filter = ExpenseFilterParams(servicePointId: pointId);
      final list = await repository.getExpenses(filter);
      expect((list as Success<List<Expense>>).value, hasLength(2));

      final summary = await repository.getExpenseSummary(filter);
      final summaryValue = (summary as Success<ExpenseSummary>).value;
      expect(summaryValue.totalAmount, Money.parse('150.25'));
      expect(summaryValue.count, 2);
      expect(summaryValue.byCategory.single.categoryName, 'Insumos');
      expect(summaryValue.byCategory.single.totalAmount, Money.parse('150.25'));

      final updated = await repository.updateExpense(
        UpdateExpenseParams(
          id: expense.id,
          concept: 'Insumos A editado',
          amount: Money.parse('75.5'),
          categoryId: categoryId,
        ),
      );
      expect((updated as Success<Expense>).value.concept, 'Insumos A editado');

      expect(await repository.deleteExpense(expense.id), isA<Success<void>>());
      expect(
        await repository.deleteExpense(expense.id),
        isA<FailureResult<void>>(),
      );
    });
  });
}
