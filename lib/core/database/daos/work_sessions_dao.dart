import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';

import '../../../features/service_points/domain/entities/service_point_status.dart';
import '../app_database.dart';
import '../tables/service_points_table.dart';
import '../tables/work_sessions_table.dart';

part 'work_sessions_dao.g.dart';

final class OpenWorkSessionDaoParams extends Equatable {
  const OpenWorkSessionDaoParams({
    required this.servicePointId,
    this.description,
    required this.openedAt,
  });

  final int servicePointId;
  final String? description;
  final DateTime openedAt;

  @override
  List<Object?> get props => [servicePointId, description, openedAt];
}

final class CloseWorkSessionDaoParams extends Equatable {
  const CloseWorkSessionDaoParams({
    required this.sessionId,
    required this.closedAt,
  });

  final int sessionId;
  final DateTime closedAt;

  @override
  List<Object?> get props => [sessionId, closedAt];
}

/// DAO transaccional para abrir, cerrar y consultar sesiones de trabajo por punto.
@DriftAccessor(tables: [WorkSessions, ServicePoints])
class WorkSessionsDao extends DatabaseAccessor<AppDatabase>
    with _$WorkSessionsDaoMixin {
  WorkSessionsDao(super.db);

  /// Lista las sesiones de un punto de servicio de la más reciente a la más antigua.
  Future<List<WorkSessionData>> getWorkSessions(int servicePointId) {
    return (select(workSessions)
          ..where((table) => table.servicePointId.equals(servicePointId))
          ..orderBy([
            (table) => OrderingTerm.desc(table.openedAt),
            (table) => OrderingTerm.desc(table.id),
          ]))
        .get();
  }

  /// Obtiene la sesión abierta actual del punto, o `null` si no hay ninguna.
  Future<WorkSessionData?> getOpenWorkSession(int servicePointId) {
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

  /// Abre una nueva sesión garantizando que el punto esté activo y sin otra sesión abierta.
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

      final trimmedDescription = params.description?.trim();
      return into(workSessions).insertReturning(
        WorkSessionsCompanion.insert(
          servicePointId: params.servicePointId,
          description: Value(
            trimmedDescription == null || trimmedDescription.isEmpty
                ? null
                : trimmedDescription,
          ),
          openedAt: params.openedAt.toUtc(),
        ),
      );
    });
  }

  /// Cierra una sesión abierta registrando su fecha y hora de cierre en UTC.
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

      await (update(
        workSessions,
      )..where((table) => table.id.equals(params.sessionId))).write(
        WorkSessionsCompanion(closedAt: Value(params.closedAt.toUtc())),
      );

      return (select(
        workSessions,
      )..where((table) => table.id.equals(params.sessionId))).getSingle();
    });
  }
}
