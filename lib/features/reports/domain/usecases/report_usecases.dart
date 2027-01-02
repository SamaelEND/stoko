import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/movement_log_entry.dart';
import '../entities/person_consumption_summary.dart';
import '../entities/reconciliation_row.dart';
import '../entities/reconciliation_snapshot.dart';
import '../repositories/reports_repository.dart';

class GetMovementLogUseCase {
  const GetMovementLogUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Result<List<MovementLogEntry>>> call(MovementLogFilterParams filter) {
    if (filter.servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getMovementLog(filter);
  }
}

class GetConsumptionByPersonUseCase {
  const GetConsumptionByPersonUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Result<List<PersonConsumptionSummary>>> call({
    required String servicePointId,
    String? personId,
    String? sessionId,
    Set<String>? sessionIds,
    Set<String>? shiftIds,
    bool onlyWithoutSession = false,
  }) {
    if (servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getConsumptionByPerson(
      servicePointId: servicePointId,
      personId: personId,
      sessionId: sessionId,
      sessionIds: sessionIds,
      shiftIds: shiftIds,
      onlyWithoutSession: onlyWithoutSession,
    );
  }
}

class GetReconciliationReportUseCase {
  const GetReconciliationReportUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Result<ReconciliationReport>> call({
    required String servicePointId,
    String? categoryId,
  }) {
    if (servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getReconciliationReport(
      servicePointId: servicePointId,
      categoryId: categoryId,
    );
  }
}

class GetReconciliationSnapshotsUseCase {
  const GetReconciliationSnapshotsUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Result<List<ReconciliationSnapshot>>> call(String servicePointId) {
    if (servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getReconciliationSnapshots(servicePointId);
  }
}

class SaveReconciliationSnapshotUseCase {
  const SaveReconciliationSnapshotUseCase(this._repository);

  final ReportsRepository _repository;

  Future<Result<ReconciliationSnapshot>> call(
    CreateReconciliationSnapshotParams params,
  ) {
    if (params.servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    if (params.scopeLabel.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Indica el nombre o categoría del cuadre.'),
        ),
      );
    }
    if (params.manualCount.isNegative) {
      return Future.value(
        const FailureResult(
          ValidationFailure('El conteo manual no puede ser negativo.'),
        ),
      );
    }
    if (!params.difference.isZero &&
        (params.note == null || params.note!.trim().isEmpty)) {
      return Future.value(
        const FailureResult(
          ValidationFailure(
            'Agrega una descripción explicando la diferencia antes de guardar el corte.',
          ),
        ),
      );
    }
    return _repository.saveReconciliationSnapshot(params);
  }
}
