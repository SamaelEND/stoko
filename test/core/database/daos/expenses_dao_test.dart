import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/expenses_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/database/daos/work_sessions_dao.dart';

void main() {
  late AppDatabase db;
  late ExpensesDao dao;
  late String pointId;
  late String personId;
  late String insumosId;
  late String transporteId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = db.expensesDao;

    final person = await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Pedro', alias: 'Pepe'),
    );
    personId = person.id;

    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Punto 1',
        startDate: DateTime(2026, 12, 1, 8),
      ),
    );
    pointId = point.id;

    // Crea categorías de gasto de prueba además de la semilla SER-001.
    final insumos = await dao.insertExpenseCategory(
      CreateExpenseCategoryDaoParams(
        code: 'INS-001',
        name: 'Insumos',
        createdAt: DateTime.utc(2026, 3, 10),
      ),
    );
    final transporte = await dao.insertExpenseCategory(
      CreateExpenseCategoryDaoParams(
        code: 'TRA-001',
        name: 'Transporte',
        createdAt: DateTime.utc(2026, 3, 10),
      ),
    );
    insumosId = insumos.id;
    transporteId = transporte.id;
  });

  tearDown(() async {
    await db.close();
  });

  group('ExpensesDao — gastos', () {
    test(
      'insertExpense asocia automáticamente la sesión abierta del punto',
      () async {
        final session = await db.workSessionsDao.openWorkSession(
          OpenWorkSessionDaoParams(
            servicePointId: pointId,
            operatorPersonId: personId,
            openedAt: DateTime.utc(2026, 3, 10, 14),
          ),
        );

        final created = await dao.insertExpense(
          CreateExpenseDaoParams(
            concept: 'Gasolina',
            amountCents: 15050,
            categoryId: transporteId,
            servicePointId: pointId,
            personId: personId,
            registeredByPersonId: personId,
            note: 'Ruta norte',
            createdAt: DateTime.utc(2026, 3, 11, 15),
          ),
        );

        expect(created.sessionId, session.id);
        final row = await dao.getExpenseById(created.id);
        expect(row, isNotNull);
        expect(row!.categoryCode, 'TRA-001');
        expect(row.categoryName, 'Transporte');
        expect(row.personName, 'Pedro');
        expect(row.personAlias, 'Pepe');
        expect(row.registeredByName, 'Pedro');
        expect(row.sessionOpenedAt, isNotNull);
        expect(row.amountCents, 15050);
        expect(row.note, 'Ruta norte');
      },
    );

    test('sin sesión abierta el gasto se guarda con sessionId null', () async {
      final created = await dao.insertExpense(
        CreateExpenseDaoParams(
          concept: 'Luz',
          amountCents: 100000,
          categoryId: insumosId,
          servicePointId: pointId,
          createdAt: DateTime.utc(2026, 3, 11, 15),
        ),
      );

      expect(created.sessionId, isNull);
    });

    test('rechaza monto no positivo y puntos cerrados', () async {
      expect(
        () => dao.insertExpense(
          CreateExpenseDaoParams(
            concept: 'Cero',
            amountCents: 0,
            categoryId: insumosId,
            servicePointId: pointId,
            createdAt: DateTime.utc(2026, 3, 11),
          ),
        ),
        throwsArgumentError,
      );

      await db.servicePointsDao.closeServicePoint(
        CloseServicePointDaoParams(
          id: pointId,
          endDate: DateTime.utc(2026, 3, 12),
        ),
      );
      expect(
        () => dao.insertExpense(
          CreateExpenseDaoParams(
            concept: 'Tardío',
            amountCents: 500,
            categoryId: insumosId,
            servicePointId: pointId,
            createdAt: DateTime.utc(2026, 3, 11),
          ),
        ),
        throwsStateError,
      );
    });

    test('filtra por categorías, persona, texto y período con fecha de sesión', () async {
      // Sesión abierta el día 10 que cruza medianoche.
      final session = await db.workSessionsDao.openWorkSession(
        OpenWorkSessionDaoParams(
          servicePointId: pointId,
          operatorPersonId: personId,
          openedAt: DateTime.utc(2026, 3, 10, 14),
        ),
      );

      final inSession = await dao.insertExpense(
        CreateExpenseDaoParams(
          concept: 'Gasolina ruta',
          amountCents: 5000,
          categoryId: transporteId,
          servicePointId: pointId,
          personId: personId,
          createdAt: DateTime.utc(2026, 3, 11, 8),
        ),
      );
      // Cierra la sesión para que el siguiente gasto no se asocie.
      await db.workSessionsDao.closeWorkSession(
        CloseWorkSessionDaoParams(
          sessionId: session.id,
          closedAt: DateTime.utc(2026, 3, 11, 16),
        ),
      );
      final withoutSession = await dao.insertExpense(
        CreateExpenseDaoParams(
          concept: 'Insumos varios',
          amountCents: 12000,
          categoryId: insumosId,
          servicePointId: pointId,
          note: 'Compra semanal',
          createdAt: DateTime.utc(2026, 3, 11, 17),
        ),
      );

      // Ambos gastos se listan sin filtros, ordenados por creación descendente.
      final all = await dao.getExpenses(
        ExpenseFilterDaoParams(servicePointId: pointId),
      );
      expect(all.map((e) => e.id), [withoutSession.id, inSession.id]);

      // Filtro por rango del día 10 local (UTC-6): el gasto de sesión cuenta el 10.
      final day10 = await dao.getExpenses(
        ExpenseFilterDaoParams(
          servicePointId: pointId,
          fromDate: DateTime.utc(2026, 3, 10, 6),
          toDate: DateTime.utc(2026, 3, 11, 5, 59, 59, 999),
        ),
      );
      expect(day10.map((e) => e.concept), ['Gasolina ruta']);

      final byCategory = await dao.getExpenses(
        ExpenseFilterDaoParams(
          servicePointId: pointId,
          categoryIds: {insumosId},
        ),
      );
      expect(byCategory.map((e) => e.concept), ['Insumos varios']);

      final byPerson = await dao.getExpenses(
        ExpenseFilterDaoParams(servicePointId: pointId, personIds: {personId}),
      );
      expect(byPerson.map((e) => e.concept), ['Gasolina ruta']);

      final bySession = await dao.getExpenses(
        ExpenseFilterDaoParams(
          servicePointId: pointId,
          sessionIds: {session.id},
        ),
      );
      expect(bySession.map((e) => e.concept), ['Gasolina ruta']);

      final bySearch = await dao.getExpenses(
        ExpenseFilterDaoParams(servicePointId: pointId, searchText: 'semanal'),
      );
      expect(bySearch.map((e) => e.concept), ['Insumos varios']);
    });

    test(
      'getExpenseCategoryTotals agrupa montos y conteos por categoría',
      () async {
        await dao.insertExpense(
          CreateExpenseDaoParams(
            concept: 'Gasolina 1',
            amountCents: 5000,
            categoryId: transporteId,
            servicePointId: pointId,
            createdAt: DateTime.utc(2026, 3, 11, 15),
          ),
        );
        await dao.insertExpense(
          CreateExpenseDaoParams(
            concept: 'Gasolina 2',
            amountCents: 2500,
            categoryId: transporteId,
            servicePointId: pointId,
            createdAt: DateTime.utc(2026, 3, 11, 16),
          ),
        );
        await dao.insertExpense(
          CreateExpenseDaoParams(
            concept: 'Insumos',
            amountCents: 12000,
            categoryId: insumosId,
            servicePointId: pointId,
            createdAt: DateTime.utc(2026, 3, 11, 17),
          ),
        );

        final totals = await dao.getExpenseCategoryTotals(
          ExpenseFilterDaoParams(servicePointId: pointId),
        );
        expect(totals, hasLength(2));
        expect(totals.first.categoryId, insumosId);
        expect(totals.first.totalAmountCents, 12000);
        expect(totals.first.count, 1);
        expect(totals.last.categoryId, transporteId);
        expect(totals.last.totalAmountCents, 7500);
        expect(totals.last.count, 2);

        final filtered = await dao.getExpenseCategoryTotals(
          ExpenseFilterDaoParams(
            servicePointId: pointId,
            categoryIds: {transporteId},
          ),
        );
        expect(filtered.single.totalAmountCents, 7500);
      },
    );

    test(
      'updateExpense conserva sesión y punto; deleteExpense elimina',
      () async {
        final session = await db.workSessionsDao.openWorkSession(
          OpenWorkSessionDaoParams(
            servicePointId: pointId,
            openedAt: DateTime.utc(2026, 3, 10, 14),
          ),
        );
        final created = await dao.insertExpense(
          CreateExpenseDaoParams(
            concept: 'Original',
            amountCents: 1000,
            categoryId: insumosId,
            servicePointId: pointId,
            createdAt: DateTime.utc(2026, 3, 11, 15),
          ),
        );

        final updated = await dao.updateExpense(
          UpdateExpenseDaoParams(
            id: created.id,
            concept: 'Corregido',
            amountCents: 2000,
            categoryId: transporteId,
            registeredByPersonId: personId,
            note: 'Nota nueva',
          ),
        );
        expect(updated, isTrue);

        final row = await dao.getExpenseById(created.id);
        expect(row!.concept, 'Corregido');
        expect(row.amountCents, 2000);
        expect(row.categoryId, transporteId);
        expect(row.registeredByPersonId, personId);
        expect(row.note, 'Nota nueva');
        expect(row.sessionId, session.id);

        expect(await dao.deleteExpense(created.id), isTrue);
        expect(await dao.getExpenseById(created.id), isNull);
        expect(await dao.deleteExpense(created.id), isFalse);
        expect(
          await dao.updateExpense(
            UpdateExpenseDaoParams(
              id: '9999',
              concept: 'Nada',
              amountCents: 100,
              categoryId: insumosId,
            ),
          ),
          isFalse,
        );
      },
    );
  });

  group('ExpensesDao — categorías', () {
    test('crea, actualiza y filtra categorías activas', () async {
      final created = await dao.insertExpenseCategory(
        CreateExpenseCategoryDaoParams(
          code: 'MAN-001',
          name: 'Mantenimiento',
          description: 'Equipos y refacciones',
          createdAt: DateTime.utc(2026, 3, 11),
        ),
      );
      expect(created.isActive, isTrue);
      expect(created.description, 'Equipos y refacciones');

      final codes = await dao.getExpenseCategoryCodes();
      expect(codes, containsAll({'SER-001', 'MAN-001'}));

      expect(
        await dao.updateExpenseCategory(
          UpdateExpenseCategoryDaoParams(
            id: created.id,
            code: 'MAN-001',
            name: 'Mantenimiento',
            description: 'Servicio preventivo',
            isActive: false,
          ),
        ),
        isTrue,
      );
      final active = await dao.getExpenseCategories(onlyActive: true);
      expect(active.any((c) => c.id == created.id), isFalse);
      var found = await dao.getExpenseCategoryById(created.id);
      expect(found!.isActive, isFalse);
      expect(found.description, 'Servicio preventivo');

      // Actualizar sin descripción la limpia (campo opcional).
      expect(
        await dao.updateExpenseCategory(
          UpdateExpenseCategoryDaoParams(
            id: created.id,
            code: 'MAN-001',
            name: 'Mantenimiento',
            isActive: false,
          ),
        ),
        isTrue,
      );
      found = await dao.getExpenseCategoryById(created.id);
      expect(found!.description, isNull);
    });
  });
}
