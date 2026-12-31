/// Tipos de movimiento admitidos para mantener trazabilidad inmutable.
enum MovementType {
  initialInventory('INITIAL_INVENTORY'),
  purchase('PURCHASE'),
  transferToSales('TRANSFER_TO_SALES'),
  returnToWarehouse('RETURN_TO_WAREHOUSE'),
  sale('SALE'),
  customerReturn('CUSTOMER_RETURN'),
  internalUse('INTERNAL_USE'),
  waste('WASTE'),
  adjustment('ADJUSTMENT');

  const MovementType(this.dbValue);

  final String dbValue;

  /// Convierte el valor persistido en SQLite al enum del dominio.
  static MovementType fromDbValue(String value) {
    return MovementType.values.firstWhere(
      (type) => type.dbValue == value,
      orElse: () =>
          throw FormatException('Tipo de movimiento desconocido: $value'),
    );
  }
}
