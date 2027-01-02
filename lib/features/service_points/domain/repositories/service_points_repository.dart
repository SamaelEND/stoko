import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../entities/carry_over_mode.dart';
import '../entities/service_point.dart';
import '../entities/service_point_status.dart';
import '../entities/work_session.dart';
import '../entities/work_shift.dart';

final class CreateServicePointParams extends Equatable {
  const CreateServicePointParams({
    required this.name,
    required this.startDate,
    this.timezone = 'America/Merida',
    this.carryOverMode = CarryOverMode.startEmpty,
    this.originPointId,
    this.selectedProductIds = const {},
  });

  final String name;
  final DateTime startDate;
  final String timezone;
  final CarryOverMode carryOverMode;
  final String? originPointId;
  final Set<String> selectedProductIds;

  @override
  List<Object?> get props => [
    name,
    startDate,
    timezone,
    carryOverMode,
    originPointId,
    selectedProductIds,
  ];
}

final class RenameServicePointParams extends Equatable {
  const RenameServicePointParams({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

final class CloseServicePointParams extends Equatable {
  const CloseServicePointParams({required this.id, required this.endDate});

  final String id;
  final DateTime endDate;

  @override
  List<Object?> get props => [id, endDate];
}

final class OpenWorkSessionParams extends Equatable {
  const OpenWorkSessionParams({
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

final class SwitchWorkShiftParams extends Equatable {
  const SwitchWorkShiftParams({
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

final class CloseWorkSessionParams extends Equatable {
  const CloseWorkSessionParams({
    required this.sessionId,
    required this.closedAt,
  });

  final String sessionId;
  final DateTime closedAt;

  @override
  List<Object?> get props => [sessionId, closedAt];
}

/// Contrato de repositorio puro del dominio para puntos de servicio y continuidad.
abstract interface class ServicePointsRepository {
  Future<Result<List<ServicePoint>>> getServicePoints({
    ServicePointStatus? status,
  });

  Future<Result<List<CarryOverCandidate>>> getCarryOverCandidates(
    String originPointId,
  );

  Future<Result<ServicePoint>> createServicePoint(
    CreateServicePointParams params,
  );

  Future<Result<ServicePoint>> renameServicePoint(
    RenameServicePointParams params,
  );

  Future<Result<ServicePoint>> closeServicePoint(
    CloseServicePointParams params,
  );

  Future<String?> getActiveServicePointId();

  Future<void> setActiveServicePointId(String? servicePointId);

  Future<Result<List<WorkSession>>> getWorkSessions(String servicePointId);

  Future<Result<List<WorkShift>>> getWorkShifts(String servicePointId);

  Future<Result<WorkSession>> openWorkSession(OpenWorkSessionParams params);

  Future<Result<WorkShift>> switchWorkShift(SwitchWorkShiftParams params);

  Future<Result<WorkSession>> closeWorkSession(CloseWorkSessionParams params);
}
