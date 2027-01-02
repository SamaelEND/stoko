import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';

/// Catálogo global de categorías para agrupar gastos operativos.
@DataClassName('ExpenseCategoryData')
@TableIndex(
  name: 'idx_expense_categories_active_name',
  columns: {#isActive, #name},
)
class ExpenseCategories extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get code => text().unique()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
