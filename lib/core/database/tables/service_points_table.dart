import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';

/// Tabla de puntos de servicio (lugares, eventos o jornadas).
@DataClassName('ServicePointData')
@TableIndex(
  name: 'idx_service_points_status_start',
  columns: {#status, #startDate},
)
class ServicePoints extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get name => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get status => text()();
  TextColumn get timezone =>
      text().withDefault(const Constant('America/Merida'))();
  TextColumn get originPointId =>
      text().nullable().references(ServicePoints, #id)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
