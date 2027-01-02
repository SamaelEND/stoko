import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';

/// Catálogo global de presentaciones/empaques reutilizables entre productos.
@DataClassName('PackageData')
@TableIndex(name: 'idx_packages_active_name', columns: {#isActive, #name})
class Packages extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
