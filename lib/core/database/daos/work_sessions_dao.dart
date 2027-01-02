import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';

import '../../../features/service_points/domain/entities/service_point_status.dart';
import '../app_database.dart';
import '../tables/service_points_table.dart';
import '../tables/work_sessions_table.dart';
import '../tables/work_shifts_table.dart';

part 'work_sessions_dao.g.dart';

final class OpenWorkSessionDaoParams extends Equatable {
  const OpenWorkSessionDaoParams({
    required this.servicePointId,
    this.description,
    this.operatorPersonId,
    this.shiftLabel,
    required this.openedAt,
  });

  final String servicePointId;
  final String? description;
  final String? operatorPersonId;
  final String? shiftLabel;
  final DateTime openedAt;

  @override
  List<Object?> get props => [
    servicePointId,
    description,
    operatorPersonId,
    shiftLabel,
    openedAt,
  ];
}

final class CloseWorkSessionDaoParams extends Equatable {
  const CloseWorkSessionDaoParams({
    required this.sessionId,
    required this.closedAt,
  });

  final String sessionId;
  final DateTime closedAt;

  @override
  List<Object?> get props => [sessionId, closedAt];
}

final class SwitchWorkShiftDaoParams extends Equatable {
  const SwitchWorkShiftDaoParams({
    required this.sessionId,
    this.personId,
    this.label,
    required this.switchedAt,
  });

  final String sessionId;
  final String? personId;
  final String? label;
  final DateTime switchedAt;

  @override
  List<Object?> get props => [sessionId, personId, label, switchedAt];
}

/// DAO transaccional para abrir, cerrar y consultar sesiones y turnos por punto.
@DriftAccessor(tables: [WorkSessions, WorkShifts, ServicePoints])
class WorkSessionsDao extends DatabaseAccessor<AppDatabase>
    with _$WorkSessionsDaoMixin {
  WorkSessionsDao(super.db);

  /// Lista las sesiones de un punto de servicio de la más reciente a la más antigua.
  Future<List<WorkSessionData>> getWorkSessions(String servicePointId) {
    return (select(workSessions)
          ..where((table) => table.servicePointId.equals(servicePointId))
          ..orderBy([
            (table) => OrderingTerm.desc(table.openedAt),
            (table) => OrderingTerm.desc(table.id),
          ]))
        .get();
  }

  /// Obtiene la sesión abierta actual del punto, o `null` si no hay ninguna.
  Future<WorkSessionData?> getOpenWorkSession(String servicePointId) {
    return (select(workSessions)
          ..where(
            (table) =>
                table.servicePointId.equals(servicePointId) &
                table.closedAt.isNull(),
          )
          ..orderBy([(table) => OrderingTerm.desc(table.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Lista todos los turnos pertenecientes a las sesiones de un punto de servicio.
  Future<List<WorkShiftData>> getWorkShiftsByServicePoint(
    String servicePointId,
  ) async {
    final query =
        select(workShifts).join([
            innerJoin(
              workSessions,
              workSessions.id.equalsExp(workShifts.sessionId),
            ),
          ])
          ..where(workSessions.servicePointId.equals(servicePointId))
          ..orderBy([
            OrderingTerm.asc(workShifts.openedAt),
            OrderingTerm.asc(workShifts.id),
          ]);
    final rows = await query.get();
    return rows.map((row) => row.readTable(workShifts)).toList(growable: false);
  }

  /// Obtiene el turno abierto actual de una sesión, o `null` si no existe.
  Future<WorkShiftData?> getOpenWorkShift(String sessionId) {
    return (select(workShifts)
          ..where(
            (table) =>
                table.sessionId.equals(sessionId) & table.closedAt.isNull(),
          )
          ..orderBy([(table) => OrderingTerm.desc(table.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Abre una nueva sesión y su primer turno en una sola transacción.
  Future<WorkSessionData> openWorkSession(OpenWorkSessionDaoParams params) {
    return transaction(() async {
      final point =
          await (select(servicePoints)
                ..where((table) => table.id.equals(params.servicePointId)))
              .getSingleOrNull();
      if (point == null) {
        throw StateError('El punto de servicio no existe.');
      }
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError('No se puede iniciar una sesión en un punto cerrado.');
      }

      final existingOpen = await getOpenWorkSession(params.servicePointId);
      if (existingOpen != null) {
        throw StateError(
          'Ya existe una sesión abierta en este punto de servicio.',
        );
      }

      final openedUtc = params.openedAt.toUtc();
      final trimmedDescription = params.description?.trim();
      final createdSession = await into(workSessions).insertReturning(
        WorkSessionsCompanion.insert(
          servicePointId: params.servicePointId,
          description: Value(
            trimmedDescription == null || trimmedDescription.isEmpty
                ? null
                : trimmedDescription,
          ),
          openedAt: openedUtc,
        ),
      );

      final trimmedShiftLabel = params.shiftLabel?.trim();
      await into(workShifts).insert(
        WorkShiftsCompanion.insert(
          sessionId: createdSession.id,
          personId: Value(params.operatorPersonId),
          label: Value(
            trimmedShiftLabel == null || trimmedShiftLabel.isEmpty
                ? null
                : trimmedShiftLabel,
          ),
          openedAt: openedUtc,
        ),
      );

      return createdSession;
    });
  }

  /// Cierra el turno abierto actual y abre uno nuevo dentro de la misma sesión.
  Future<WorkShiftData> switchWorkShift(SwitchWorkShiftDaoParams params) {
    return transaction(() async {
      final session = await (select(
        workSessions,
      )..where((table) => table.id.equals(params.sessionId))).getSingleOrNull();
      if (session == null) {
        throw StateError('La sesión de trabajo no existe.');
      }
      if (session.closedAt != null) {
        throw StateError('No se puede cambiar de turno en una sesión cerrada.');
      }

      final switchedUtc = params.switchedAt.toUtc();
      await (update(workShifts)..where(
            (table) =>
                table.sessionId.equals(params.sessionId) &
                table.closedAt.isNull(),
          ))
          .write(WorkShiftsCompanion(closedAt: Value(switchedUtc)));

      final trimmedLabel = params.label?.trim();
      return into(workShifts).insertReturning(
        WorkShiftsCompanion.insert(
          sessionId: params.sessionId,
          personId: Value(params.personId),
          label: Value(
            trimmedLabel == null || trimmedLabel.isEmpty ? null : trimmedLabel,
          ),
          openedAt: switchedUtc,
        ),
      );
    });
  }

  /// Cierra una sesión abierta y cualquier turno activo en ella en UTC.
  Future<WorkSessionData> closeWorkSession(CloseWorkSessionDaoParams params) {
    return transaction(() async {
      final existing = await (select(
        workSessions,
      )..where((table) => table.id.equals(params.sessionId))).getSingleOrNull();
      if (existing == null) {
        throw StateError('La sesión de trabajo no existe.');
      }
      if (existing.closedAt != null) {
        throw StateError('La sesión de trabajo ya fue cerrada.');
      }

      final closedUtc = params.closedAt.toUtc();
      await (update(workShifts)..where(
            (table) =>
                table.sessionId.equals(params.sessionId) &
                table.closedAt.isNull(),
          ))
          .write(WorkShiftsCompanion(closedAt: Value(closedUtc)));

      await (update(workSessions)
            ..where((table) => table.id.equals(params.sessionId)))
          .write(WorkSessionsCompanion(closedAt: Value(closedUtc)));

      return (select(
        workSessions,
      )..where((table) => table.id.equals(params.sessionId))).getSingle();
    });
  }
}
