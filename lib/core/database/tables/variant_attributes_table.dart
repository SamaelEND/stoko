import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';

/// Catálogo global de atributos de variante reutilizables (ej. Color, Talla, Tipo, Tamaño).
@DataClassName('VariantAttributeData')
@TableIndex(
  name: 'idx_variant_attributes_active_name',
  columns: {#isActive, #name},
)
class VariantAttributes extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get name => text().unique()();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
