import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';

/// Catálogo ligero de personal o personas para etiquetar consumos y ventas.
@DataClassName('PersonData')
@TableIndex(name: 'idx_people_active_name', columns: {#isActive, #name})
@TableIndex(name: 'idx_people_active_name', columns: {#isActive, #name})
class People extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get name => text().unique()();
  TextColumn get alias => text().nullable()();
  BoolColumn get canAttend => boolean().withDefault(const Constant(true))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
