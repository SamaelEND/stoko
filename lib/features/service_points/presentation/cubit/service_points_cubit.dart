import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../../../core/utils/timezone_controller.dart';
import '../../domain/entities/carry_over_mode.dart';
import '../../domain/entities/service_point.dart';
import '../../domain/repositories/service_points_repository.dart';
import '../../domain/usecases/service_point_usecases.dart';
import 'service_points_state.dart';

/// Cubit para listar, seleccionar, crear con continuidad y cerrar puntos de servicio.
class ServicePointsCubit extends Cubit<ServicePointsState> {
  ServicePointsCubit({
    required this._getServicePoints,
    required this._getCarryOverCandidates,
    required this._createServicePoint,
    this._renameServicePoint,
    required this._closeServicePoint,
    required this._getActiveServicePointId,
    required this._setActiveServicePointId,
  }) : super(const ServicePointsState());

  final GetServicePointsUseCase _getServicePoints;
  final GetCarryOverCandidatesUseCase _getCarryOverCandidates;
  final CreateServicePointUseCase _createServicePoint;
  final RenameServicePointUseCase? _renameServicePoint;
  final CloseServicePointUseCase _closeServicePoint;
  final GetActiveServicePointIdUseCase _getActiveServicePointId;
  final SetActiveServicePointIdUseCase _setActiveServicePointId;

  Future<void> loadAll() async {
    emit(state.copyWith(status: ServicePointsStatus.loading, clearError: true));
    try {
      final result = await _getServicePoints();
      if (isClosed) return;
      switch (result) {
        case FailureResult(:final failure):
          emit(
            state.copyWith(
              status: ServicePointsStatus.failure,
              errorMessage: failure.message,
            ),
          );
        case Success(:final value):
          final storedActiveId = await _getActiveServicePointId();
          final resolvedActiveId = _resolveActivePointId(value, storedActiveId);
          if (resolvedActiveId != storedActiveId) {
            await _setActiveServicePointId(resolvedActiveId);
          }
          if (isClosed) return;
          _syncTimezoneFor(value, resolvedActiveId);
          emit(
            state.copyWith(
              status: ServicePointsStatus.loaded,
              servicePoints: value,
              activePointId: resolvedActiveId,
              clearActivePointId: resolvedActiveId == null,
              clearError: true,
            ),
          );
      }
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ServicePointsStatus.failure,
          errorMessage: 'No se pudieron cargar los puntos de servicio: $error',
        ),
      );
    }
  }

  Future<void> selectActivePoint(String servicePointId) async {
    if (state.activePointId == servicePointId) return;
    await _setActiveServicePointId(servicePointId);
    if (isClosed) return;
    _syncTimezoneFor(state.servicePoints, servicePointId);
    emit(state.copyWith(activePointId: servicePointId));
  }

  Future<Result<List<CarryOverCandidate>>> loadCarryOverCandidates(
    String originPointId,
  ) {
    return _getCarryOverCandidates(originPointId);
  }

  /// Crea el punto y lo selecciona automáticamente como punto activo.
  Future<String?> createServicePoint(CreateServicePointParams params) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await _createServicePoint(params);
    if (isClosed) {
      return switch (result) {
        FailureResult(:final failure) => failure.message,
        Success() => null,
      };
    }
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success(:final value):
        await _setActiveServicePointId(value.id);
        final listResult = await _getServicePoints();
        final points = listResult is Success<List<ServicePoint>>
            ? listResult.value
            : [value, ...state.servicePoints];
        _syncTimezoneFor(points, value.id);
        emit(
          state.copyWith(
            status: ServicePointsStatus.loaded,
            isSubmitting: false,
            servicePoints: points,
            activePointId: value.id,
          ),
        );
        return null;
    }
  }

  Future<String?> renameServicePoint({
    required String servicePointId,
    required String name,
  }) async {
    final useCase = _renameServicePoint;
    if (useCase == null) {
      return 'Edición de punto de servicio no configurada.';
    }
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await useCase(
      RenameServicePointParams(id: servicePointId, name: name),
    );
    if (isClosed) {
      return switch (result) {
        FailureResult(:final failure) => failure.message,
        Success() => null,
      };
    }
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success():
        final listResult = await _getServicePoints();
        final points = listResult is Success<List<ServicePoint>>
            ? listResult.value
            : state.servicePoints;
        emit(
          state.copyWith(
            status: ServicePointsStatus.loaded,
            isSubmitting: false,
            servicePoints: points,
          ),
        );
        return null;
    }
  }

  Future<String?> closeServicePoint(String servicePointId) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await _closeServicePoint(
      CloseServicePointParams(
        id: servicePointId,
        endDate: DateTime.now().toUtc(),
      ),
    );
    if (isClosed) {
      return switch (result) {
        FailureResult(:final failure) => failure.message,
        Success() => null,
      };
    }
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success():
        final listResult = await _getServicePoints();
        final points = listResult is Success<List<ServicePoint>>
            ? listResult.value
            : state.servicePoints;
        final nextActiveId = _resolveActivePointId(points, state.activePointId);
        await _setActiveServicePointId(nextActiveId);
        _syncTimezoneFor(points, nextActiveId);
        emit(
          state.copyWith(
            status: ServicePointsStatus.loaded,
            isSubmitting: false,
            servicePoints: points,
            activePointId: nextActiveId,
            clearActivePointId: nextActiveId == null,
          ),
        );
        return null;
    }
  }

  void _syncTimezoneFor(List<ServicePoint> points, String? activeId) {
    final active = activeId == null
        ? null
        : points.where((p) => p.id == activeId).firstOrNull;
    setActivePointTimezone(active?.timezone);
  }

  /// Conserva la selección si aún existe; de lo contrario elige el punto activo más reciente.
  String? _resolveActivePointId(List<ServicePoint> points, String? currentId) {
    if (points.isEmpty) return null;
    if (currentId != null && points.any((p) => p.id == currentId)) {
      return currentId;
    }
    for (final point in points) {
      if (point.isActive) return point.id;
    }
    return points.first.id;
  }
}
