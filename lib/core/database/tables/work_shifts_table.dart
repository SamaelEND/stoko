import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'people_table.dart';
import 'work_sessions_table.dart';

/// Turnos (relevos) dentro de una sesión de trabajo del día.
@DataClassName('WorkShiftData')
@TableIndex(
  name: 'idx_work_shifts_session_closed',
  columns: {#sessionId, #closedAt},
)
@TableIndex(name: 'idx_work_shifts_person', columns: {#personId})
class WorkShifts extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get sessionId =>
      text().references(WorkSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get personId =>
      text().nullable().references(People, #id, onDelete: KeyAction.setNull)();
  TextColumn get label => text().nullable()();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
