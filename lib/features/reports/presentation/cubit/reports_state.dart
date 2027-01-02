import 'package:equatable/equatable.dart';

import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/domain/entities/work_shift.dart';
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
    this.workShifts = const [],
    this.errorMessage,
  });

  final ReportsStatus status;
  final String? servicePointId;
  final ReconciliationReport? reconciliation;
  final List<MovementLogEntry> movementLog;
  final List<PersonConsumptionSummary> personConsumption;
  final List<ReconciliationSnapshot> snapshots;
  final List<WorkSession> workSessions;
  final List<WorkShift> workShifts;
  final String? errorMessage;

  WorkSession? get openWorkSession {
    for (final session in workSessions) {
      if (session.isOpen) return session;
    }
    return null;
  }

  WorkShift? get openWorkShift {
    final openSession = openWorkSession;
    if (openSession == null) return null;
    for (final shift in workShifts) {
      if (shift.sessionId == openSession.id && shift.isOpen) return shift;
    }
    return null;
  }

  bool get isFirstShiftInOpenSession {
    final openSession = openWorkSession;
    if (openSession == null) return true;
    return workShifts.where((s) => s.sessionId == openSession.id).length <= 1;
  }

  ReportsState copyWith({
    ReportsStatus? status,
    String? servicePointId,
    ReconciliationReport? reconciliation,
    bool clearReconciliation = false,
    List<MovementLogEntry>? movementLog,
    List<PersonConsumptionSummary>? personConsumption,
    List<ReconciliationSnapshot>? snapshots,
    List<WorkSession>? workSessions,
    List<WorkShift>? workShifts,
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
      workShifts: workShifts ?? this.workShifts,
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
    workShifts,
    errorMessage,
  ];
}
