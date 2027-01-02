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
    this.fromDate,
    this.toDate,
  });

  final String servicePointId;
  final String? categoryId;
  final String? productId;
  final String? personId;
  final String? sessionId;
  final bool onlyWithoutSession;
  final MovementType? type;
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
    required String servicePointId,
    String? personId,
    String? sessionId,
    Set<String>? sessionIds,
    Set<String>? shiftIds,
    bool onlyWithoutSession = false,
  });

  Future<Result<ReconciliationReport>> getReconciliationReport({
    required String servicePointId,
    String? categoryId,
  });

  Future<Result<List<ReconciliationSnapshot>>> getReconciliationSnapshots(
    String servicePointId,
  );

  Future<Result<ReconciliationSnapshot>> saveReconciliationSnapshot(
    CreateReconciliationSnapshotParams params,
  );
}
