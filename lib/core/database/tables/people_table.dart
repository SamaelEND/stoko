import 'package:drift/drift.dart';

/// Catálogo ligero de personal o personas para etiquetar consumos y ventas.
@DataClassName('PersonData')
class People extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get alias => text().nullable()();
  BoolColumn get canAttend => boolean().withDefault(const Constant(true))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
