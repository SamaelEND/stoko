import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../entities/inventory_item.dart';
import '../entities/movement.dart';
import '../entities/movement_type.dart';
import '../entities/point_stock.dart';
import '../entities/stock_zone.dart';
import '../repositories/inventory_repository.dart';

class GetPointInventoryUseCase {
  const GetPointInventoryUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<List<InventoryItem>>> call(int servicePointId) async {
    if (servicePointId <= 0) {
      return const FailureResult(
        ValidationFailure('Selecciona un punto de servicio válido.'),
      );
    }
    return _repository.getPointInventory(servicePointId);
  }
}

class GetRecentMovementsUseCase {
  const GetRecentMovementsUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<List<Movement>>> call(int servicePointId, {int limit = 30}) {
    return _repository.getRecentMovements(servicePointId, limit: limit);
  }
}

/// Valida reglas de negocio, convierte empaque -> unidad base y registra el movimiento.
class RegisterMovementUseCase {
  const RegisterMovementUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<Movement>> call(RegisterMovementRequest request) async {
    if (!request.inputQuantity.isPositive) {
      return const FailureResult(
        ValidationFailure('La cantidad debe ser mayor a cero.'),
      );
    }

    // Conversión exacta de empaques a unidad base (aritmética Decimal).
    late final Quantity baseQuantity;
    final activePackage =
        request.selectedPackage ??
        (request.usePackage ? request.product.primaryPackage : null);
    if (request.usePackage || request.selectedPackage != null) {
      if (activePackage == null) {
        return const FailureResult(
          ValidationFailure('Este producto no tiene empaque configurado.'),
        );
      }
      baseQuantity = Quantity(
        request.inputQuantity.value * activePackage.quantityPerPackage.value,
      );
    } else {
      baseQuantity = request.inputQuantity;
    }

    if (!request.product.allowDecimals && !baseQuantity.value.isInteger) {
      return const FailureResult(
        ValidationFailure(
          'Este producto no permite decimales; captura una cantidad entera.',
        ),
      );
    }

    if (request.totalCost != null && request.totalCost!.isNegative) {
      return const FailureResult(
        ValidationFailure('El costo no puede ser negativo.'),
      );
    }

    final normalizedNote = _normalizeNote(request.note);
    if (request.type == MovementType.adjustment && normalizedNote == null) {
      return const FailureResult(
        ValidationFailure('Indica un motivo breve para el ajuste.'),
      );
    }

    // Valida stock disponible en salidas, traspasos y ajustes negativos.
    final stockFailure = await _validateAvailableStock(
      request: request,
      baseQuantity: baseQuantity,
    );
    if (stockFailure != null) {
      return FailureResult(stockFailure);
    }

    return _repository.recordMovement(
      RecordMovementParams(
        servicePointId: request.servicePointId,
        productId: request.product.id,
        personId: request.personId,
        type: request.type,
        zone: request.zone,
        quantity: baseQuantity,
        isPositive: request.isPositive,
        sendToWaste: request.sendToWaste,
        totalCost: request.totalCost,
        note: normalizedNote,
        createdAt: request.createdAt,
      ),
    );
  }

  Future<Failure?> _validateAvailableStock({
    required RegisterMovementRequest request,
    required Quantity baseQuantity,
  }) async {
    final StockZone? sourceZone = switch (request.type) {
      MovementType.transferToSales => StockZone.warehouse,
      MovementType.returnToWarehouse => StockZone.sales,
      MovementType.sale ||
      MovementType.internalUse ||
      MovementType.waste => request.zone,
      MovementType.adjustment when !request.isPositive => request.zone,
      _ => null,
    };

    if (sourceZone == null) return null;

    final stockResult = await _repository.getProductStock(
      servicePointId: request.servicePointId,
      productId: request.product.id,
    );
    if (stockResult case FailureResult(:final failure)) {
      return failure;
    }

    final stock = (stockResult as Success<PointStock?>).value;
    final available = sourceZone == StockZone.warehouse
        ? (stock?.warehouseStock ?? Quantity.zero)
        : (stock?.salesStock ?? Quantity.zero);

    if (available.compareTo(baseQuantity) < 0) {
      final zoneLabel = sourceZone == StockZone.warehouse ? 'Bodega' : 'Venta';
      final availableText = available.format(
        allowDecimals: request.product.allowDecimals,
      );
      return ValidationFailure(
        'Stock insuficiente en $zoneLabel (disponible: $availableText ${request.product.baseUnit}).',
      );
    }
    return null;
  }
}

/// Valida y registra una venta multi-artículo de forma atómica desde el carrito.
class RegisterSaleUseCase {
  const RegisterSaleUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<List<Movement>>> call(RegisterSaleRequest request) async {
    if (request.servicePointId <= 0) {
      return const FailureResult(
        ValidationFailure('Selecciona un punto de servicio válido.'),
      );
    }
    if (request.lines.isEmpty) {
      return const FailureResult(
        ValidationFailure('Agrega al menos un producto al carrito.'),
      );
    }

    final aggregateByProduct = <int, Quantity>{};
    final productNames = <int, String>{};
    final lines = <RecordSaleLineParams>[];

    for (final line in request.lines) {
      if (!line.quantity.isPositive) {
        return FailureResult(
          ValidationFailure(
            'La cantidad de ${line.product.name} debe ser mayor a cero.',
          ),
        );
      }
      if (!line.product.allowDecimals && !line.quantity.value.isInteger) {
        return FailureResult(
          ValidationFailure(
            '${line.product.name} no permite decimales; ajusta la cantidad.',
          ),
        );
      }
      if (line.unitPrice.isNegative) {
        return const FailureResult(
          ValidationFailure('El precio de venta no puede ser negativo.'),
        );
      }

      final previous = aggregateByProduct[line.product.id] ?? Quantity.zero;
      aggregateByProduct[line.product.id] = previous + line.quantity;
      productNames[line.product.id] = line.product.name;
      lines.add(
        RecordSaleLineParams(
          productId: line.product.id,
          quantity: line.quantity,
          // El subtotal se calcula exacto y se redondea a centavos con Money.
          totalCost: Money(line.unitPrice.value * line.quantity.value),
        ),
      );
    }

    // Valida stock disponible en Venta por producto (aunque se repita en líneas).
    for (final entry in aggregateByProduct.entries) {
      final stockResult = await _repository.getProductStock(
        servicePointId: request.servicePointId,
        productId: entry.key,
      );
      if (stockResult case FailureResult(:final failure)) {
        return FailureResult(failure);
      }
      final stock = (stockResult as Success<PointStock?>).value;
      final available = stock?.salesStock ?? Quantity.zero;
      if (available.compareTo(entry.value) < 0) {
        final productName = productNames[entry.key] ?? 'el producto';
        return FailureResult(
          ValidationFailure(
            'Stock insuficiente en Venta para $productName '
            '(disponible: ${available.toString()}).',
          ),
        );
      }
    }

    return _repository.recordSale(
      RecordSaleParams(
        servicePointId: request.servicePointId,
        personId: request.personId,
        lines: lines,
        note: _normalizeNote(request.note),
        createdAt: request.createdAt,
      ),
    );
  }
}

/// Compara el conteo físico real contra el saldo del sistema y genera AJUSTE o MERMA.
class RegisterPhysicalCountUseCase {
  const RegisterPhysicalCountUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<Movement?>> call(PhysicalCountRequest request) async {
    if (request.countedQuantity.isNegative) {
      return const FailureResult(
        ValidationFailure('El conteo físico no puede ser negativo.'),
      );
    }
    if (!request.product.allowDecimals &&
        !request.countedQuantity.value.isInteger) {
      return const FailureResult(
        ValidationFailure(
          'Este producto no permite decimales; ingresa un conteo entero.',
        ),
      );
    }

    final stockResult = await _repository.getProductStock(
      servicePointId: request.servicePointId,
      productId: request.product.id,
    );
    if (stockResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }

    final stock = (stockResult as Success<PointStock?>).value;
    final current = request.zone == StockZone.warehouse
        ? (stock?.warehouseStock ?? Quantity.zero)
        : (stock?.salesStock ?? Quantity.zero);

    final diff = request.countedQuantity - current;
    if (diff.isZero) {
      return const Success(null);
    }

    final isSurplus = diff.isPositive;
    final absQuantity = isSurplus ? diff : Quantity(-diff.value);
    final movementType = (!isSurplus && request.recordShortageAsWaste)
        ? MovementType.waste
        : MovementType.adjustment;
    final customNote = _normalizeNote(request.note);
    final note = customNote == null
        ? 'Conteo físico'
        : 'Conteo físico: $customNote';

    final recorded = await _repository.recordMovement(
      RecordMovementParams(
        servicePointId: request.servicePointId,
        productId: request.product.id,
        type: movementType,
        zone: request.zone,
        quantity: absQuantity,
        isPositive: isSurplus,
        note: note,
        createdAt: request.createdAt,
      ),
    );
    return switch (recorded) {
      Success(:final value) => Success(value),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }
}

String? _normalizeNote(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}
