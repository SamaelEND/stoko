import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../entities/movement_log_entry.dart';
import '../entities/person_consumption_summary.dart';
import '../entities/reconciliation_row.dart';
import '../entities/reconciliation_snapshot.dart';

final class MovementLogFilterParams extends Equatable {
  const MovementLogFilterParams({
    required this.servicePointId,
    this.categoryId,
    this.productId,
    this.personId,
    this.sessionId,
    this.onlyWithoutSession = false,
    this.type,
    this.includeVoided = true,
    this.fromDate,
    this.toDate,
  });

  final int servicePointId;
  final int? categoryId;
  final int? productId;
  final int? personId;
  final int? sessionId;
  final bool onlyWithoutSession;
  final MovementType? type;
  final bool includeVoided;
  final DateTime? fromDate;
  final DateTime? toDate;

  @override
  List<Object?> get props => [
    servicePointId,
    categoryId,
    productId,
    personId,
    sessionId,
    onlyWithoutSession,
    type,
    includeVoided,
    fromDate,
    toDate,
  ];
}

/// Contrato puro del dominio para Bitácora, Consumo por Personal y Cuadrante de Cuadre.
abstract interface class ReportsRepository {
  Future<Result<List<MovementLogEntry>>> getMovementLog(
    MovementLogFilterParams filter,
  );

  Future<Result<List<PersonConsumptionSummary>>> getConsumptionByPerson({
    required int servicePointId,
    int? personId,
    int? sessionId,
    Set<int>? sessionIds,
    bool onlyWithoutSession = false,
  });

  Future<Result<ReconciliationReport>> getReconciliationReport({
    required int servicePointId,
    int? categoryId,
  });

  Future<Result<List<ReconciliationSnapshot>>> getReconciliationSnapshots(
    int servicePointId,
  );

  Future<Result<ReconciliationSnapshot>> saveReconciliationSnapshot(
    CreateReconciliationSnapshotParams params,
  );
}
