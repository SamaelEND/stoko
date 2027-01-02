import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/catalogs_dao.dart';
import '../../../../core/database/daos/service_points_dao.dart';
import '../../../../core/database/daos/work_sessions_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/carry_over_mode.dart';
import '../../domain/entities/service_point.dart';
import '../../domain/entities/service_point_status.dart';
import '../../domain/entities/work_session.dart';
import '../../domain/entities/work_shift.dart';
import '../../domain/repositories/service_points_repository.dart';
import '../models/service_point_mappers.dart';

/// Implementación local de [ServicePointsRepository] con Drift y [SharedPreferences].
class ServicePointsRepositoryImpl implements ServicePointsRepository {
  ServicePointsRepositoryImpl({
    required this._servicePointsDao,
    required this._catalogsDao,
    this._workSessionsDao,
    this._preferences,
  });

  static const String _activePointKey = 'stoko_active_service_point_id';

  final ServicePointsDao _servicePointsDao;
  final CatalogsDao _catalogsDao;
  final WorkSessionsDao? _workSessionsDao;
  final SharedPreferences? _preferences;
  String? _inMemoryActivePointId;

  @override
  Future<Result<List<ServicePoint>>> getServicePoints({
    ServicePointStatus? status,
  }) async {
    try {
      final rows = await _servicePointsDao.getServicePoints(status: status);
      return Success(
        rows.map(ServicePointMappers.fromData).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<CarryOverCandidate>>> getCarryOverCandidates(
    String originPointId,
  ) async {
    try {
      final origin = await _servicePointsDao.getServicePointById(originPointId);
      if (origin == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el punto de servicio de origen.'),
        );
      }

      final (stocks, products) = await (
        _servicePointsDao.getStocksByServicePoint(originPointId),
        _catalogsDao.getProducts(),
      ).wait;

      final productsById = <String, ProductData>{
        for (final product in products) product.id: product,
      };
      return Success(
        ServicePointMappers.buildCandidates(
          stocks: stocks,
          productsById: productsById,
        ),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<ServicePoint>> createServicePoint(
    CreateServicePointParams params,
  ) async {
    try {
      var carryOverItems = const <CarryOverStockDaoItem>[];
      if (params.carryOverMode != CarryOverMode.startEmpty) {
        final originId = params.originPointId!;
        final origin = await _servicePointsDao.getServicePointById(originId);
        if (origin == null) {
          return const FailureResult(
            NotFoundFailure('El punto de servicio de origen no existe.'),
          );
        }
        final originStocks = await _servicePointsDao.getStocksByServicePoint(
          originId,
        );
        carryOverItems = ServicePointMappers.buildCarryOverItems(
          mode: params.carryOverMode,
          originStocks: originStocks,
          selectedProductIds: params.selectedProductIds,
        );
      }

      final created = await _servicePointsDao.createServicePointWithCarryOver(
        CreateServicePointWithCarryOverDaoParams(
          name: params.name,
          startDate: params.startDate,
          timezone: params.timezone,
          originPointId: params.originPointId,
          carryOverItems: carryOverItems,
        ),
      );
      return Success(ServicePointMappers.fromData(created));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<ServicePoint>> renameServicePoint(
    RenameServicePointParams params,
  ) async {
    try {
      final existing = await _servicePointsDao.getServicePointById(params.id);
      if (existing == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el punto de servicio.'),
        );
      }
      final updated = await _servicePointsDao.updateServicePoint(
        UpdateServicePointDaoParams(
          id: existing.id,
          name: params.name,
          startDate: existing.startDate,
          endDate: existing.endDate,
        ),
      );
      if (!updated) {
        return const FailureResult(
          NotFoundFailure('No se pudo actualizar el punto de servicio.'),
        );
      }
      final refreshed = await _servicePointsDao.getServicePointById(params.id);
      if (refreshed == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el punto de servicio.'),
        );
      }
      return Success(ServicePointMappers.fromData(refreshed));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<ServicePoint>> closeServicePoint(
    CloseServicePointParams params,
  ) async {
    try {
      final existing = await _servicePointsDao.getServicePointById(params.id);
      if (existing == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el punto de servicio.'),
        );
      }
      if (existing.status == ServicePointStatus.closed.dbValue) {
        return const FailureResult(
          ValidationFailure('El punto de servicio ya se encuentra cerrado.'),
        );
      }

      final closed = await _servicePointsDao.closeServicePoint(
        CloseServicePointDaoParams(id: params.id, endDate: params.endDate),
      );
      if (!closed) {
        return const FailureResult(
          NotFoundFailure('No se pudo cerrar el punto de servicio.'),
        );
      }

      final refreshed = await _servicePointsDao.getServicePointById(params.id);
      if (refreshed == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el punto de servicio.'),
        );
      }
      return Success(ServicePointMappers.fromData(refreshed));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<String?> getActiveServicePointId() async {
    if (_preferences != null) {
      final raw = _preferences.get(_activePointKey);
      if (raw is String) return raw;
      if (raw != null) {
        // Limpia claves legadas (ej. `int` previo a UUIDv7) para evitar TypeError.
        await _preferences.remove(_activePointKey);
      }
      return null;
    }
    return _inMemoryActivePointId;
  }

  @override
  Future<void> setActiveServicePointId(String? servicePointId) async {
    _inMemoryActivePointId = servicePointId;
    if (_preferences == null) return;
    if (servicePointId == null) {
      await _preferences.remove(_activePointKey);
    } else {
      await _preferences.setString(_activePointKey, servicePointId);
    }
  }

  @override
  Future<Result<List<WorkSession>>> getWorkSessions(
    String servicePointId,
  ) async {
    final dao = _workSessionsDao;
    if (dao == null) return const Success(<WorkSession>[]);
    try {
      final rows = await dao.getWorkSessions(servicePointId);
      return Success(
        rows
            .map(ServicePointMappers.workSessionFromData)
            .toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<WorkShift>>> getWorkShifts(String servicePointId) async {
    final dao = _workSessionsDao;
    if (dao == null) return const Success(<WorkShift>[]);
    try {
      final rows = await dao.getWorkShiftsByServicePoint(servicePointId);
      return Success(
        rows.map(ServicePointMappers.workShiftFromData).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<WorkSession>> openWorkSession(
    OpenWorkSessionParams params,
  ) async {
    final dao = _workSessionsDao;
    if (dao == null) {
      return const FailureResult(
        UnexpectedFailure('El módulo de sesiones no está configurado.'),
      );
    }
    try {
      final created = await dao.openWorkSession(
        OpenWorkSessionDaoParams(
          servicePointId: params.servicePointId,
          description: params.description,
          operatorPersonId: params.operatorPersonId,
          shiftLabel: params.shiftLabel,
          openedAt: params.openedAt,
        ),
      );
      return Success(ServicePointMappers.workSessionFromData(created));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<WorkShift>> switchWorkShift(
    SwitchWorkShiftParams params,
  ) async {
    final dao = _workSessionsDao;
    if (dao == null) {
      return const FailureResult(
        UnexpectedFailure('El módulo de turnos no está configurado.'),
      );
    }
    try {
      final created = await dao.switchWorkShift(
        SwitchWorkShiftDaoParams(
          sessionId: params.sessionId,
          personId: params.personId,
          label: params.label,
          switchedAt: params.switchedAt,
        ),
      );
      return Success(ServicePointMappers.workShiftFromData(created));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<WorkSession>> closeWorkSession(
    CloseWorkSessionParams params,
  ) async {
    final dao = _workSessionsDao;
    if (dao == null) {
      return const FailureResult(
        UnexpectedFailure('El módulo de sesiones no está configurado.'),
      );
    }
    try {
      final closed = await dao.closeWorkSession(
        CloseWorkSessionDaoParams(
          sessionId: params.sessionId,
          closedAt: params.closedAt,
        ),
      );
      return Success(ServicePointMappers.workSessionFromData(closed));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  Failure _mapError(Object error) {
    if (error is SqliteException) {
      return DatabaseFailure('Error de base de datos: ${error.message}');
    }
    if (error is ArgumentError) {
      return ValidationFailure(error.message?.toString() ?? 'Datos inválidos.');
    }
    if (error is StateError) {
      return ValidationFailure(error.message);
    }
    return UnexpectedFailure('Ocurrió un error inesperado: $error');
  }
}
