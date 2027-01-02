import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'variant_attributes_table.dart';

/// Valores reutilizables asociados a un atributo de variante (ej. Rojo, M, Abierta).
@DataClassName('VariantAttributeValueData')
@TableIndex(
  name: 'idx_variant_attr_values_attr',
  columns: {#attributeId, #isActive},
)
class VariantAttributeValues extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get attributeId =>
      text().references(VariantAttributes, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {attributeId, name},
  ];
}
