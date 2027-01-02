import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/inventory_usecases.dart';
import 'inventory_state.dart';

/// Cubit operativo del Dashboard de inventario (Bodega/Venta, movimientos y conteo físico).
class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit({
    required this._getPointInventory,
    required this._getRecentMovements,
    required this._registerMovement,
    required this._registerSale,
    required this._registerPhysicalCount,
    this._allocateGeneralStockToVariant,
    this._consolidateVariantsToGeneral,
  }) : super(const InventoryState());

  final GetPointInventoryUseCase _getPointInventory;
  final GetRecentMovementsUseCase _getRecentMovements;
  final RegisterMovementUseCase _registerMovement;
  final RegisterSaleUseCase _registerSale;
  final RegisterPhysicalCountUseCase _registerPhysicalCount;
  final AllocateGeneralStockToVariantUseCase? _allocateGeneralStockToVariant;
  final ConsolidateVariantsToGeneralUseCase? _consolidateVariantsToGeneral;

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
        await _reloadData(request.servicePointId);
        return null;
    }
  }

  /// Registra una venta multi-artículo atómica y recarga el inventario del punto.
  Future<String?> registerSale(RegisterSaleRequest request) async {
    if (state.isSubmitting) {
      return 'Ya hay una operación en curso.';
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await _registerSale(request);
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
    if (isClosed) {
      return switch (result) {
        FailureResult(:final failure) => (
          error: failure.message,
          adjusted: false,
        ),
        Success(:final value) => (error: null, adjusted: value != null),
      };
    }
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return (error: failure.message, adjusted: false);
      case Success(:final value):
        await _reloadData(request.servicePointId);
        return (error: null, adjusted: value != null);
    }
  }

  Future<String?> allocateGeneralStockToVariant(
    AllocateGeneralStockRequest request,
  ) async {
    final useCase = _allocateGeneralStockToVariant;
    if (useCase == null) {
      return 'Operación de reparto a variante no disponible.';
    }
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await useCase(request);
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
        await _reloadData(request.servicePointId);
        return null;
    }
  }

  Future<String?> consolidateVariantsToGeneral({
    required int servicePointId,
    required int productId,
  }) async {
    final useCase = _consolidateVariantsToGeneral;
    if (useCase == null) {
      return 'Operación de consolidación no disponible.';
    }
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));

    final result = await useCase(
      servicePointId: servicePointId,
      productId: productId,
      createdAt: DateTime.now(),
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
        await _reloadData(servicePointId);
        return null;
    }
  }

  Future<void> _reloadData(int servicePointId) async {
    final (inventoryResult, movementsResult) = await (
      _getPointInventory(servicePointId),
      _getRecentMovements(servicePointId),
    ).wait;
    if (isClosed) return;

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
