/// Zona de almacenamiento dentro de un punto de servicio.
enum StockZone {
  warehouse('WAREHOUSE'),
  sales('SALES');

  const StockZone(this.dbValue);

  final String dbValue;

  /// Convierte el valor persistido en SQLite al enum del dominio.
  static StockZone fromDbValue(String value) {
    return StockZone.values.firstWhere(
      (zone) => zone.dbValue == value,
      orElse: () => throw FormatException('Zona de stock desconocida: $value'),
    );
  }
}
