import 'package:drift/drift.dart';

/// Catálogo global de presentaciones/empaques reutilizables entre productos.
@DataClassName('PackageData')
class Packages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
