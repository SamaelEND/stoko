import 'package:drift/drift.dart';

import 'expense_categories_table.dart';
import 'people_table.dart';
import 'service_points_table.dart';
import 'work_sessions_table.dart';

/// Bitácora de gastos operativos con montos en centavos (escala ×100).
@DataClassName('ExpenseData')
@TableIndex(
  name: 'idx_expenses_point_created',
  columns: {#servicePointId, #createdAt},
)
@TableIndex(
  name: 'idx_expenses_point_category',
  columns: {#servicePointId, #categoryId},
)
@TableIndex(
  name: 'idx_expenses_point_session',
  columns: {#servicePointId, #sessionId},
)
@TableIndex(
  name: 'idx_expenses_point_person',
  columns: {#servicePointId, #personId},
)
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get concept => text()();
  IntColumn get amountCents => integer()();
  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();
  IntColumn get servicePointId => integer().references(ServicePoints, #id)();
  @ReferenceName('expensesSpender')
  IntColumn get personId => integer().nullable().references(People, #id)();
  @ReferenceName('expensesRegisteredBy')
  IntColumn get registeredByPersonId =>
      integer().nullable().references(People, #id)();
  IntColumn get sessionId => integer().nullable().references(
    WorkSessions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
