import 'package:drift/drift.dart';

import 'products_table.dart';

/// Presentaciones / empaques configurados para un producto (ej. Caja de 24, Caja de 12).
@DataClassName('ProductPackageData')
class ProductPackages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get quantityPerPackageThousandths => integer()();
}
