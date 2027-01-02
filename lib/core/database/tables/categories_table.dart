import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';

/// Catálogo global de categorías para agrupar productos y reportes.
@DataClassName('CategoryData')
@TableIndex(name: 'idx_categories_active_name', columns: {#isActive, #name})
@TableIndex(name: 'idx_categories_active_name', columns: {#isActive, #name})
class Categories extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get code => text().unique()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
