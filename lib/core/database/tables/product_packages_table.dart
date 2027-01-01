import 'package:drift/drift.dart';

import 'packages_table.dart';
import 'products_table.dart';

/// Asignación de una presentación del catálogo a un producto con su equivalencia propia.
@DataClassName('ProductPackageData')
class ProductPackages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();
  IntColumn get packageId =>
      integer().references(Packages, #id, onDelete: KeyAction.restrict)();
  IntColumn get quantityPerPackageThousandths => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {productId, packageId},
  ];
}
