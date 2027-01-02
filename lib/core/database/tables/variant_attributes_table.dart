import 'package:drift/drift.dart';

/// Catálogo global de atributos de variante reutilizables (ej. Color, Talla, Tipo, Tamaño).
@DataClassName('VariantAttributeData')
class VariantAttributes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}
