import 'package:drift/drift.dart';

import '../../../features/service_points/domain/entities/service_point_status.dart';
import '../app_database.dart';
import '../tables/expense_categories_table.dart';
import '../tables/expenses_table.dart';
import '../tables/people_table.dart';
import '../tables/service_points_table.dart';
import '../tables/work_sessions_table.dart';
import 'expenses_dao_params.dart';

export 'expenses_dao_params.dart';

part 'expenses_dao.g.dart';

/// DAO de bitácora y categorías de gastos con consultas SQL exactas (centavos).
@DriftAccessor(
  tables: [Expenses, ExpenseCategories, People, WorkSessions, ServicePoints],
)
class ExpensesDao extends DatabaseAccessor<AppDatabase>
    with _$ExpensesDaoMixin {
  ExpensesDao(super.db);

  Future<List<ExpenseCategoryData>> getExpenseCategories({
    bool onlyActive = false,
  }) {
    final query = select(expenseCategories)
      ..orderBy([(table) => OrderingTerm.asc(table.name)]);
    if (onlyActive) {
      query.where((table) => table.isActive.equals(true));
    }
    return query.get();
  }

  Future<ExpenseCategoryData?> getExpenseCategoryById(String id) {
    return (select(
      expenseCategories,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<List<String>> getExpenseCategoryCodes() async {
    final rows = await select(expenseCategories).get();
    return rows.map((row) => row.code).toList(growable: false);
  }

  Future<ExpenseCategoryData> insertExpenseCategory(
    CreateExpenseCategoryDaoParams params,
  ) {
    return into(expenseCategories).insertReturning(
      ExpenseCategoriesCompanion.insert(
        code: params.code,
        name: params.name,
        description: Value(params.description),
        isActive: Value(params.isActive),
        createdAt: params.createdAt.toUtc(),
      ),
    );
  }

  Future<bool> updateExpenseCategory(UpdateExpenseCategoryDaoParams params) {
    return transaction(() async {
      final updatedRows =
          await (update(
            expenseCategories,
          )..where((table) => table.id.equals(params.id))).write(
            ExpenseCategoriesCompanion(
              code: Value(params.code),
              name: Value(params.name),
              description: Value(params.description),
              isActive: Value(params.isActive),
            ),
          );
      return updatedRows > 0;
    });
  }

  /// Registra un gasto y lo vincula automáticamente a la sesión abierta del punto.
  Future<ExpenseData> insertExpense(CreateExpenseDaoParams params) {
    if (params.amountCents <= 0) {
      throw ArgumentError('El monto del gasto debe ser mayor a cero.');
    }

    return transaction(() async {
      final point =
          await (select(servicePoints)
                ..where((table) => table.id.equals(params.servicePointId)))
              .getSingleOrNull();
      if (point == null) {
        throw StateError('El punto de servicio no existe.');
      }
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError('No se puede registrar un gasto en un punto cerrado.');
      }

      // Asocia el gasto a la sesión abierta del punto (misma regla que movimientos).
      final openSession =
          await (select(workSessions)
                ..where(
                  (table) =>
                      table.servicePointId.equals(params.servicePointId) &
                      table.closedAt.isNull(),
                )
                ..orderBy([(table) => OrderingTerm.desc(table.id)])
                ..limit(1))
              .getSingleOrNull();

      return await into(expenses).insertReturning(
        ExpensesCompanion.insert(
          concept: params.concept,
          amountCents: params.amountCents,
          categoryId: params.categoryId,
          servicePointId: params.servicePointId,
          personId: Value(params.personId),
          registeredByPersonId: Value(params.registeredByPersonId),
          sessionId: Value(openSession?.id),
          note: Value(params.note),
          createdAt: params.createdAt.toUtc(),
        ),
      );
    });
  }

  /// Actualiza los datos editables del gasto; sesión y punto permanecen intactos.
  Future<bool> updateExpense(UpdateExpenseDaoParams params) async {
    if (params.amountCents <= 0) {
      throw ArgumentError('El monto del gasto debe ser mayor a cero.');
    }
    final updatedRows =
        await (update(
          expenses,
        )..where((table) => table.id.equals(params.id))).write(
          ExpensesCompanion(
            concept: Value(params.concept),
            amountCents: Value(params.amountCents),
            categoryId: Value(params.categoryId),
            personId: Value(params.personId),
            registeredByPersonId: Value(params.registeredByPersonId),
            note: Value(params.note),
          ),
        );
    return updatedRows > 0;
  }

  Future<bool> deleteExpense(String id) async {
    final deletedRows = await (delete(
      expenses,
    )..where((table) => table.id.equals(id))).go();
    return deletedRows > 0;
  }

  /// Lista los gastos del punto con joins de categoría, personas y sesión,
  /// filtrados por período (fecha efectiva `COALESCE(opened_at, created_at)`).
  Future<List<ExpenseDaoRow>> getExpenses(ExpenseFilterDaoParams filter) async {
    final rows = await _selectExpenseRows(filter);
    return rows.map(_rowFromQuery).toList(growable: false);
  }

  /// Gasto individual por id con nombres mostrables (para el detalle).
  Future<ExpenseDaoRow?> getExpenseById(String id) async {
    final rows = await customSelect(
      _expenseRowsSql(whereClause: 'e.id = ?'),
      variables: [Variable.withString(id)],
      readsFrom: {expenses, expenseCategories, people, workSessions},
    ).get();
    if (rows.isEmpty) return null;
    return _rowFromQuery(rows.first);
  }

  /// Total y desglose por categoría de gasto del filtro activo (una pasada).
  Future<List<ExpenseCategoryTotalDaoRow>> getExpenseCategoryTotals(
    ExpenseFilterDaoParams filter,
  ) async {
    final (whereSql, variables) = _expenseFilterClauses(filter);
    final sql =
        '''
      SELECT
        e.category_id AS category_id,
        COALESCE(SUM(e.amount_cents), 0) AS total_amount_cents,
        COUNT(*) AS total_count
      FROM expenses e
      INNER JOIN expense_categories c ON c.id = e.category_id
      LEFT JOIN people pe ON pe.id = e.person_id
      LEFT JOIN work_sessions s ON s.id = e.session_id
      WHERE $whereSql
      GROUP BY e.category_id
      ORDER BY total_amount_cents DESC, category_id ASC
    ''';
    final rows = await customSelect(
      sql,
      variables: variables,
      readsFrom: {expenses, expenseCategories, people, workSessions},
    ).get();
    return rows
        .map(
          (row) => ExpenseCategoryTotalDaoRow(
            categoryId: row.read<String>('category_id'),
            totalAmountCents: row.read<int>('total_amount_cents'),
            count: row.read<int>('total_count'),
          ),
        )
        .toList(growable: false);
  }

  Future<List<QueryRow>> _selectExpenseRows(
    ExpenseFilterDaoParams filter,
  ) async {
    final (whereSql, variables) = _expenseFilterClauses(filter);
    final sql = _expenseRowsSql(whereClause: whereSql);
    return customSelect(
      sql,
      variables: variables,
      readsFrom: {expenses, expenseCategories, people, workSessions},
    ).get();
  }

  String _expenseRowsSql({required String whereClause}) {
    return '''
      SELECT
        e.id AS id,
        e.concept AS concept,
        e.amount_cents AS amount_cents,
        e.category_id AS category_id,
        c.code AS category_code,
        c.name AS category_name,
        e.service_point_id AS service_point_id,
        e.person_id AS person_id,
        pe.name AS person_name,
        pe.alias AS person_alias,
        e.registered_by_person_id AS registered_by_person_id,
        rpe.name AS registered_by_name,
        rpe.alias AS registered_by_alias,
        e.session_id AS session_id,
        s.opened_at AS session_opened_at,
        s.closed_at AS session_closed_at,
        e.note AS note,
        e.created_at AS created_at
      FROM expenses e
      INNER JOIN expense_categories c ON c.id = e.category_id
      LEFT JOIN people pe ON pe.id = e.person_id
      LEFT JOIN people rpe ON rpe.id = e.registered_by_person_id
      LEFT JOIN work_sessions s ON s.id = e.session_id
      WHERE $whereClause
      ORDER BY e.created_at DESC, e.id DESC
    ''';
  }

  /// Construye el WHERE completo con la fecha efectiva por sesión y todos los filtros.
  (String, List<Variable<Object>>) _expenseFilterClauses(
    ExpenseFilterDaoParams filter,
  ) {
    final whereClauses = <String>['e.service_point_id = ?'];
    final variables = <Variable<Object>>[
      Variable.withString(filter.servicePointId),
    ];

    // Fecha efectiva: la sesión abierta agrupa el gasto en su día de apertura.
    if (filter.fromDate != null) {
      whereClauses.add('COALESCE(s.opened_at, e.created_at) >= ?');
      variables.add(Variable.withDateTime(filter.fromDate!.toUtc()));
    }
    if (filter.toDate != null) {
      whereClauses.add('COALESCE(s.opened_at, e.created_at) <= ?');
      variables.add(Variable.withDateTime(filter.toDate!.toUtc()));
    }
    if (filter.categoryIds.isNotEmpty) {
      whereClauses.add(
        _inClause('e.category_id', filter.categoryIds, variables),
      );
    }
    if (filter.personIds.isNotEmpty) {
      whereClauses.add(_inClause('e.person_id', filter.personIds, variables));
    }
    if (filter.sessionIds.isNotEmpty) {
      whereClauses.add(_inClause('e.session_id', filter.sessionIds, variables));
    }
    final search = filter.searchText?.trim().toLowerCase();
    if (search != null && search.isNotEmpty) {
      whereClauses.add(
        '(LOWER(e.concept) LIKE ? OR LOWER(COALESCE(e.note, \'\')) LIKE ? '
        'OR LOWER(c.name) LIKE ?)',
      );
      final pattern = '%$search%';
      variables
        ..add(Variable.withString(pattern))
        ..add(Variable.withString(pattern))
        ..add(Variable.withString(pattern));
    }

    return (whereClauses.join(' AND '), variables);
  }

  /// Cláusula `columna IN (?, ...)` con sus variables enlazadas.
  String _inClause(
    String column,
    Set<String> ids,
    List<Variable<Object>> variables,
  ) {
    final placeholders = List.filled(ids.length, '?').join(', ');
    for (final id in ids) {
      variables.add(Variable.withString(id));
    }
    return '$column IN ($placeholders)';
  }

  ExpenseDaoRow _rowFromQuery(QueryRow row) {
    return ExpenseDaoRow(
      id: row.read<String>('id'),
      concept: row.read<String>('concept'),
      amountCents: row.read<int>('amount_cents'),
      categoryId: row.read<String>('category_id'),
      categoryCode: row.read<String>('category_code'),
      categoryName: row.read<String>('category_name'),
      servicePointId: row.read<String>('service_point_id'),
      personId: row.read<String?>('person_id'),
      personName: row.read<String?>('person_name'),
      personAlias: row.read<String?>('person_alias'),
      registeredByPersonId: row.read<String?>('registered_by_person_id'),
      registeredByName: row.read<String?>('registered_by_name'),
      registeredByAlias: row.read<String?>('registered_by_alias'),
      sessionId: row.read<String?>('session_id'),
      sessionOpenedAt: row.readNullable<DateTime>('session_opened_at'),
      sessionClosedAt: row.readNullable<DateTime>('session_closed_at'),
      note: row.read<String?>('note'),
      createdAt: row.read<DateTime>('created_at'),
    );
  }
}
