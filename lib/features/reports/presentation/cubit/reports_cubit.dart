import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/domain/entities/work_shift.dart';
import '../../../service_points/domain/repositories/service_points_repository.dart';
import '../../../service_points/domain/usecases/service_point_usecases.dart';
import '../../domain/entities/movement_log_entry.dart';
import '../../domain/entities/person_consumption_summary.dart';
import '../../domain/entities/reconciliation_row.dart';
import '../../domain/entities/reconciliation_snapshot.dart';
import '../../domain/repositories/reports_repository.dart';
import '../../domain/usecases/report_usecases.dart';
import 'reports_state.dart';

/// Cubit que coordina el Cuadrante de Cuadre, la Bitácora, Consumo por Personal
/// y las sesiones de trabajo del punto seleccionado.
class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit({
    required this._getReconciliationReport,
    required this._getMovementLog,
    required this._getConsumptionByPerson,
    this._getReconciliationSnapshots,
    this._saveReconciliationSnapshot,
    this._getWorkSessions,
    this._getWorkShifts,
    this._openWorkSession,
    this._switchWorkShift,
    this._closeWorkSession,
  }) : super(const ReportsState());

  final GetReconciliationReportUseCase _getReconciliationReport;
  final GetMovementLogUseCase _getMovementLog;
  final GetConsumptionByPersonUseCase _getConsumptionByPerson;
  final GetReconciliationSnapshotsUseCase? _getReconciliationSnapshots;
  final SaveReconciliationSnapshotUseCase? _saveReconciliationSnapshot;
  final GetWorkSessionsUseCase? _getWorkSessions;
  final GetWorkShiftsUseCase? _getWorkShifts;
  final OpenWorkSessionUseCase? _openWorkSession;
  final SwitchWorkShiftUseCase? _switchWorkShift;
  final CloseWorkSessionUseCase? _closeWorkSession;

  Future<void> loadForServicePoint(String? servicePointId) async {
    if (servicePointId == null) {
      emit(
        const ReportsState(
          status: ReportsStatus.loaded,
          movementLog: [],
          personConsumption: [],
          workSessions: [],
          workShifts: [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ReportsStatus.loading,
        servicePointId: servicePointId,
        clearError: true,
      ),
    );

    try {
      final (
        reconciliationRes,
        logRes,
        consumptionRes,
        snapshotsRes,
        sessionsRes,
        shiftsRes,
      ) = await (
        _getReconciliationReport(servicePointId: servicePointId),
        _getMovementLog(
          MovementLogFilterParams(servicePointId: servicePointId),
        ),
        _getConsumptionByPerson(servicePointId: servicePointId),
        _getReconciliationSnapshots != null
            ? _getReconciliationSnapshots(servicePointId)
            : Future.value(const Success<List<ReconciliationSnapshot>>([])),
        _getWorkSessions != null
            ? _getWorkSessions(servicePointId)
            : Future.value(const Success<List<WorkSession>>([])),
        _getWorkShifts != null
            ? _getWorkShifts(servicePointId)
            : Future.value(const Success<List<WorkShift>>([])),
      ).wait;
      if (isClosed) return;

      if (reconciliationRes case FailureResult(:final failure)) {
        emit(
          state.copyWith(
            status: ReportsStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }
      if (logRes case FailureResult(:final failure)) {
        emit(
          state.copyWith(
            status: ReportsStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }
      if (consumptionRes case FailureResult(:final failure)) {
        emit(
          state.copyWith(
            status: ReportsStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }

      final snapshots = snapshotsRes is Success<List<ReconciliationSnapshot>>
          ? snapshotsRes.value
          : const <ReconciliationSnapshot>[];
      final sessions = sessionsRes is Success<List<WorkSession>>
          ? sessionsRes.value
          : const <WorkSession>[];
      final shifts = shiftsRes is Success<List<WorkShift>>
          ? shiftsRes.value
          : const <WorkShift>[];

      emit(
        state.copyWith(
          status: ReportsStatus.loaded,
          servicePointId: servicePointId,
          reconciliation:
              (reconciliationRes as Success<ReconciliationReport>).value,
          movementLog: (logRes as Success<List<MovementLogEntry>>).value,
          personConsumption:
              (consumptionRes as Success<List<PersonConsumptionSummary>>).value,
          snapshots: snapshots,
          workSessions: sessions,
          workShifts: shifts,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ReportsStatus.failure,
          errorMessage: 'No se pudieron cargar los reportes: $error',
        ),
      );
    }
  }

  /// Abre una nueva sesión de trabajo (y su primer turno) y actualiza el estado.
  Future<String?> openWorkSession({
    required String servicePointId,
    String? description,
    String? operatorPersonId,
    String? shiftLabel,
    DateTime? openedAt,
  }) async {
    final useCase = _openWorkSession;
    if (useCase == null) {
      return 'El manejo de sesiones no está configurado.';
    }
    final result = await useCase(
      OpenWorkSessionParams(
        servicePointId: servicePointId,
        description: description,
        operatorPersonId: operatorPersonId,
        shiftLabel: shiftLabel,
        openedAt: (openedAt ?? DateTime.now()).toUtc(),
      ),
    );
    switch (result) {
      case Success():
        await _reloadWorkSessions(servicePointId);
        return null;
      case FailureResult(:final failure):
        return failure.message;
    }
  }

  /// Realiza un relevo de turno dentro de la sesión abierta actual.
  Future<String?> switchWorkShift({
    required String servicePointId,
    required String sessionId,
    String? personId,
    String? label,
    DateTime? switchedAt,
  }) async {
    final useCase = _switchWorkShift;
    if (useCase == null) {
      return 'El manejo de turnos no está configurado.';
    }
    final result = await useCase(
      SwitchWorkShiftParams(
        sessionId: sessionId,
        personId: personId,
        label: label,
        switchedAt: (switchedAt ?? DateTime.now()).toUtc(),
      ),
    );
    switch (result) {
      case Success():
        await _reloadWorkSessions(servicePointId);
        return null;
      case FailureResult(:final failure):
        return failure.message;
    }
  }

  /// Cierra la sesión de trabajo activa y actualiza el estado.
  Future<String?> closeWorkSession({
    required String servicePointId,
    required String sessionId,
    DateTime? closedAt,
  }) async {
    final useCase = _closeWorkSession;
    if (useCase == null) {
      return 'El manejo de sesiones no está configurado.';
    }
    final result = await useCase(
      CloseWorkSessionParams(
        sessionId: sessionId,
        closedAt: (closedAt ?? DateTime.now()).toUtc(),
      ),
    );
    switch (result) {
      case Success():
        await _reloadWorkSessions(servicePointId);
        return null;
      case FailureResult(:final failure):
        return failure.message;
    }
  }

  /// Recarga únicamente el resumen de consumo por personal filtrado por sesión/turnos.
  Future<void> filterConsumptionBySession({
    required String servicePointId,
    String? sessionId,
    Set<String>? sessionIds,
    Set<String>? shiftIds,
    bool onlyWithoutSession = false,
  }) async {
    final result = await _getConsumptionByPerson(
      servicePointId: servicePointId,
      sessionId: sessionId,
      sessionIds: sessionIds,
      shiftIds: shiftIds,
      onlyWithoutSession: onlyWithoutSession,
    );
    if (isClosed) return;
    if (result case Success(:final value)) {
      if (state.servicePointId == servicePointId) {
        emit(state.copyWith(personConsumption: value));
      }
    }
  }

  Future<void> _reloadWorkSessions(String servicePointId) async {
    final getSessions = _getWorkSessions;
    if (getSessions == null) return;
    final (sessionsRes, shiftsRes) = await (
      getSessions(servicePointId),
      _getWorkShifts != null
          ? _getWorkShifts(servicePointId)
          : Future.value(const Success<List<WorkShift>>([])),
    ).wait;
    if (isClosed) return;
    if (sessionsRes case Success(:final value)) {
      if (state.servicePointId == servicePointId) {
        final nextShifts = shiftsRes is Success<List<WorkShift>>
            ? shiftsRes.value
            : state.workShifts;
        emit(state.copyWith(workSessions: value, workShifts: nextShifts));
      }
    }
  }

  /// Guarda una instantánea de cuadre en el historial y recarga la lista.
  Future<String?> saveSnapshot(
    CreateReconciliationSnapshotParams params,
  ) async {
    final saveUseCase = _saveReconciliationSnapshot;
    if (saveUseCase == null) {
      return 'El guardado de historial no está configurado.';
    }
    final result = await saveUseCase(params);
    switch (result) {
      case Success():
        await loadForServicePoint(params.servicePointId);
        return null;
      case FailureResult(:final failure):
        return failure.message;
    }
  }
}
