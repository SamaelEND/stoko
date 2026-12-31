import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../entities/carry_over_mode.dart';
import '../entities/service_point.dart';
import '../entities/service_point_status.dart';
import '../entities/work_session.dart';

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
  final int? originPointId;
  final Set<int> selectedProductIds;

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

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

final class CloseServicePointParams extends Equatable {
  const CloseServicePointParams({required this.id, required this.endDate});

  final int id;
  final DateTime endDate;

  @override
  List<Object?> get props => [id, endDate];
}

final class OpenWorkSessionParams extends Equatable {
  const OpenWorkSessionParams({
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

final class CloseWorkSessionParams extends Equatable {
  const CloseWorkSessionParams({
    required this.sessionId,
    required this.closedAt,
  });

  final int sessionId;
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
    int originPointId,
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

  Future<int?> getActiveServicePointId();

  Future<void> setActiveServicePointId(int? servicePointId);

  Future<Result<List<WorkSession>>> getWorkSessions(int servicePointId);

  Future<Result<WorkSession>> openWorkSession(OpenWorkSessionParams params);

  Future<Result<WorkSession>> closeWorkSession(CloseWorkSessionParams params);
}
