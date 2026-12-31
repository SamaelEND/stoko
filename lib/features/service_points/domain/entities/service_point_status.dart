/// Estado operativo de un punto de servicio.
enum ServicePointStatus {
  active('ACTIVE'),
  closed('CLOSED');

  const ServicePointStatus(this.dbValue);

  final String dbValue;

  /// Convierte el valor persistido en SQLite al enum del dominio.
  static ServicePointStatus fromDbValue(String value) {
    return ServicePointStatus.values.firstWhere(
      (status) => status.dbValue == value,
      orElse: () => throw FormatException(
        'Estado de punto de servicio desconocido: $value',
      ),
    );
  }
}
