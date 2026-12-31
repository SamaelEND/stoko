import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/inventory_usecases.dart';
import 'inventory_state.dart';

/// Cubit operativo del Dashboard de inventario (Bodega/Venta, movimientos, conteo físico y anulaciones).
class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit({
    required this._getPointInventory,
    required this._getRecentMovements,
    required this._registerMovement,
    required this._voidMovement,
    required this._registerPhysicalCount,
  }) : super(const InventoryState());

  final GetPointInventoryUseCase _getPointInventory;
  final GetRecentMovementsUseCase _getRecentMovements;
  final RegisterMovementUseCase _registerMovement;
  final VoidMovementUseCase _voidMovement;
  final RegisterPhysicalCountUseCase _registerPhysicalCount;

  Future<void> loadForServicePoint(int? servicePointId) async {
    if (servicePointId == null) {
      emit(
        const InventoryState(
          status: InventoryStatus.loaded,
          items: [],
          recentMovements: [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: InventoryStatus.loading,
        servicePointId: servicePointId,
        clearError: true,
      ),
    );
    await _reloadData(servicePointId);
  }

  Future<String?> registerMovement(RegisterMovementRequest request) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await _registerMovement(request);
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success():
        await _reloadData(request.servicePointId);
        return null;
    }
  }

  Future<({String? error, bool adjusted})> registerPhysicalCount(
    PhysicalCountRequest request,
  ) async {
    if (state.isSubmitting) return (error: null, adjusted: false);
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await _registerPhysicalCount(request);
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return (error: failure.message, adjusted: false);
      case Success(:final value):
        await _reloadData(request.servicePointId);
        return (error: null, adjusted: value != null);
    }
  }

  Future<String?> voidMovement(
    int movementId, {
    String? reason,
    Quantity? quantity,
    bool sendToWaste = false,
  }) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await _voidMovement(
      movementId,
      reason: reason,
      quantity: quantity,
      sendToWaste: sendToWaste,
    );
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success():
        final pointId = state.servicePointId;
        if (pointId != null) {
          await _reloadData(pointId);
        } else {
          emit(state.copyWith(isSubmitting: false));
        }
        return null;
    }
  }

  Future<void> _reloadData(int servicePointId) async {
    final (inventoryResult, movementsResult) = await (
      _getPointInventory(servicePointId),
      _getRecentMovements(servicePointId),
    ).wait;

    if (inventoryResult case FailureResult(:final failure)) {
      emit(
        state.copyWith(
          status: InventoryStatus.failure,
          isSubmitting: false,
          errorMessage: failure.message,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: InventoryStatus.loaded,
        servicePointId: servicePointId,
        isSubmitting: false,
        items: (inventoryResult as Success<List<InventoryItem>>).value,
        recentMovements: movementsResult is Success<List<Movement>>
            ? movementsResult.value
            : state.recentMovements,
        clearError: true,
      ),
    );
  }
}
