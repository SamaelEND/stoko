import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../entities/carry_over_mode.dart';
import '../entities/service_point.dart';
import '../entities/service_point_status.dart';
import '../entities/work_session.dart';
import '../entities/work_shift.dart';
import '../repositories/service_points_repository.dart';

class GetServicePointsUseCase {
  const GetServicePointsUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<List<ServicePoint>>> call({ServicePointStatus? status}) {
    return _repository.getServicePoints(status: status);
  }
}

class GetCarryOverCandidatesUseCase {
  const GetCarryOverCandidatesUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<List<CarryOverCandidate>>> call(String originPointId) async {
    if (originPointId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona un punto de servicio de origen válido.'),
      );
    }
    return _repository.getCarryOverCandidates(originPointId);
  }
}

class CreateServicePointUseCase {
  const CreateServicePointUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<ServicePoint>> call(CreateServicePointParams params) async {
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre del punto de servicio es obligatorio.'),
      );
    }
    if (params.carryOverMode != CarryOverMode.startEmpty &&
        (params.originPointId == null ||
            params.originPointId!.trim().isEmpty)) {
      return const FailureResult(
        ValidationFailure(
          'Selecciona el punto de servicio de origen para arrastrar sobrante.',
        ),
      );
    }

    return _repository.createServicePoint(
      CreateServicePointParams(
        name: normalizedName,
        startDate: params.startDate,
        timezone: params.timezone,
        carryOverMode: params.carryOverMode,
        originPointId: params.carryOverMode == CarryOverMode.startEmpty
            ? null
            : params.originPointId,
        selectedProductIds: params.carryOverMode == CarryOverMode.startEmpty
            ? const {}
            : params.selectedProductIds,
      ),
    );
  }
}

class RenameServicePointUseCase {
  const RenameServicePointUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<ServicePoint>> call(RenameServicePointParams params) async {
    if (params.id.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Punto de servicio inválido.'),
      );
    }
    final normalizedName = TextNormalizer.toTitleCase(params.name);
    if (normalizedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre del punto de servicio es obligatorio.'),
      );
    }
    return _repository.renameServicePoint(
      RenameServicePointParams(id: params.id, name: normalizedName),
    );
  }
}

class CloseServicePointUseCase {
  const CloseServicePointUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<ServicePoint>> call(CloseServicePointParams params) async {
    if (params.id.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Punto de servicio inválido.'),
      );
    }
    return _repository.closeServicePoint(params);
  }
}

class GetActiveServicePointIdUseCase {
  const GetActiveServicePointIdUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<String?> call() => _repository.getActiveServicePointId();
}

class SetActiveServicePointIdUseCase {
  const SetActiveServicePointIdUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<void> call(String? servicePointId) =>
      _repository.setActiveServicePointId(servicePointId);
}

class GetWorkSessionsUseCase {
  const GetWorkSessionsUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<List<WorkSession>>> call(String servicePointId) {
    if (servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getWorkSessions(servicePointId);
  }
}

class OpenWorkSessionUseCase {
  const OpenWorkSessionUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<WorkSession>> call(OpenWorkSessionParams params) {
    if (params.servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.openWorkSession(params);
  }
}

class GetWorkShiftsUseCase {
  const GetWorkShiftsUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<List<WorkShift>>> call(String servicePointId) {
    if (servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.getWorkShifts(servicePointId);
  }
}

class SwitchWorkShiftUseCase {
  const SwitchWorkShiftUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<WorkShift>> call(SwitchWorkShiftParams params) {
    if (params.sessionId.trim().isEmpty) {
      return Future.value(
        const FailureResult(ValidationFailure('Sesión de trabajo inválida.')),
      );
    }
    return _repository.switchWorkShift(params);
  }
}

class CloseWorkSessionUseCase {
  const CloseWorkSessionUseCase(this._repository);

  final ServicePointsRepository _repository;

  Future<Result<WorkSession>> call(CloseWorkSessionParams params) {
    if (params.sessionId.trim().isEmpty) {
      return Future.value(
        const FailureResult(ValidationFailure('Sesión de trabajo inválida.')),
      );
    }
    return _repository.closeWorkSession(params);
  }
}
