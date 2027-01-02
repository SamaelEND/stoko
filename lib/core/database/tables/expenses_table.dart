import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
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
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get concept => text()();
  IntColumn get amountCents => integer()();
  TextColumn get categoryId => text().references(ExpenseCategories, #id)();
  TextColumn get servicePointId => text().references(ServicePoints, #id)();
  @ReferenceName('expensesSpender')
  TextColumn get personId => text().nullable().references(People, #id)();
  @ReferenceName('expensesRegisteredBy')
  TextColumn get registeredByPersonId =>
      text().nullable().references(People, #id)();
  TextColumn get sessionId => text().nullable().references(
    WorkSessions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
