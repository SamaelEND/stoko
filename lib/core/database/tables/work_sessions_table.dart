import 'package:drift/drift.dart';

import 'service_points_table.dart';

/// Sesiones de trabajo (turnos o jornadas) dentro de un punto de servicio.
@DataClassName('WorkSessionData')
@TableIndex(
  name: 'idx_work_sessions_point_closed',
  columns: {#servicePointId, #closedAt},
)
class WorkSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get servicePointId =>
      integer().references(ServicePoints, #id, onDelete: KeyAction.cascade)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();
}
