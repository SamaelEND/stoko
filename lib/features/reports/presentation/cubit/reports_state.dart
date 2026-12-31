import 'package:equatable/equatable.dart';

import '../../../service_points/domain/entities/work_session.dart';
import '../../domain/entities/movement_log_entry.dart';
import '../../domain/entities/person_consumption_summary.dart';
import '../../domain/entities/reconciliation_row.dart';
import '../../domain/entities/reconciliation_snapshot.dart';

enum ReportsStatus { initial, loading, loaded, failure }

final class ReportsState extends Equatable {
  const ReportsState({
    this.status = ReportsStatus.initial,
    this.servicePointId,
    this.reconciliation,
    this.movementLog = const [],
    this.personConsumption = const [],
    this.snapshots = const [],
    this.workSessions = const [],
    this.errorMessage,
  });

  final ReportsStatus status;
  final int? servicePointId;
  final ReconciliationReport? reconciliation;
  final List<MovementLogEntry> movementLog;
  final List<PersonConsumptionSummary> personConsumption;
  final List<ReconciliationSnapshot> snapshots;
  final List<WorkSession> workSessions;
  final String? errorMessage;

  WorkSession? get openWorkSession {
    for (final session in workSessions) {
      if (session.isOpen) return session;
    }
    return null;
  }

  ReportsState copyWith({
    ReportsStatus? status,
    int? servicePointId,
    ReconciliationReport? reconciliation,
    bool clearReconciliation = false,
    List<MovementLogEntry>? movementLog,
    List<PersonConsumptionSummary>? personConsumption,
    List<ReconciliationSnapshot>? snapshots,
    List<WorkSession>? workSessions,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReportsState(
      status: status ?? this.status,
      servicePointId: servicePointId ?? this.servicePointId,
      reconciliation: clearReconciliation
          ? null
          : (reconciliation ?? this.reconciliation),
      movementLog: movementLog ?? this.movementLog,
      personConsumption: personConsumption ?? this.personConsumption,
      snapshots: snapshots ?? this.snapshots,
      workSessions: workSessions ?? this.workSessions,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    servicePointId,
    reconciliation,
    movementLog,
    personConsumption,
    snapshots,
    workSessions,
    errorMessage,
  ];
}
