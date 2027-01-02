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

  Future<Result<List<InventoryItem>>> call(String servicePointId) async {
    if (servicePointId.trim().isEmpty) {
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

  Future<Result<List<Movement>>> call(String servicePointId, {int limit = 30}) {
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

    // Si el movimiento especifica una variante concreta, siempre impacta el saldo
    // de esa variante (nunca se desvía silenciosamente a stock general).
    final stockVariantId = request.variant?.id;
    final resolvedVariantLabel = request.variantLabel ?? request.variant?.label;

    return _repository.recordMovement(
      RecordMovementParams(
        servicePointId: request.servicePointId,
        productId: request.product.id,
        variantId: request.variant?.id,
        variantLabel: resolvedVariantLabel,
        stockVariantId: stockVariantId,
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

    final stockVariantId = request.variant?.id;
    final stockResult = await _repository.getProductStock(
      servicePointId: request.servicePointId,
      productId: request.product.id,
      variantId: stockVariantId,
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
    if (request.servicePointId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona un punto de servicio válido.'),
      );
    }
    if (request.lines.isEmpty) {
      return const FailureResult(
        ValidationFailure('Agrega al menos un producto al carrito.'),
      );
    }

    final aggregateByStockKey = <(String, String?), Quantity>{};
    final displayNames = <(String, String?), String>{};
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

      final stockVariantId = line.product.trackStockByVariant
          ? line.variant?.id
          : null;
      final key = (line.product.id, stockVariantId);
      final previous = aggregateByStockKey[key] ?? Quantity.zero;
      aggregateByStockKey[key] = previous + line.quantity;
      final resolvedLabel = line.variantLabel ?? line.variant?.label;
      displayNames[key] = resolvedLabel == null
          ? line.product.name
          : '${line.product.name} ($resolvedLabel)';
      lines.add(
        RecordSaleLineParams(
          productId: line.product.id,
          variantId: line.variant?.id,
          variantLabel: resolvedLabel,
          stockVariantId: stockVariantId,
          quantity: line.quantity,
          // El subtotal se calcula exacto y se redondea a centavos con Money.
          totalCost: Money(line.unitPrice.value * line.quantity.value),
        ),
      );
    }

    // Valida stock disponible en Venta + Bodega + respaldo General por (producto, variante).
    final generalShortfallByProduct = <String, Quantity>{};
    final generalAvailableByProduct = <String, Quantity>{};

    for (final entry in aggregateByStockKey.entries) {
      final (productId, stockVariantId) = entry.key;
      final stockResult = await _repository.getProductStock(
        servicePointId: request.servicePointId,
        productId: productId,
        variantId: stockVariantId,
      );
      if (stockResult case FailureResult(:final failure)) {
        return FailureResult(failure);
      }
      final stock = (stockResult as Success<PointStock?>).value;
      final ownTotal =
          (stock?.salesStock ?? Quantity.zero) +
          (stock?.warehouseStock ?? Quantity.zero);

      if (ownTotal.compareTo(entry.value) >= 0) continue;

      if (stockVariantId == null) {
        final productName = displayNames[entry.key] ?? 'el producto';
        return FailureResult(
          ValidationFailure(
            'Stock insuficiente en Venta y Bodega para $productName '
            '(disponible: ${ownTotal.toString()}).',
          ),
        );
      }

      // Variante con faltante: verifica respaldo en stock General del producto.
      final neededFromGeneral = entry.value - ownTotal;
      if (!generalAvailableByProduct.containsKey(productId)) {
        final baseRes = await _repository.getProductStock(
          servicePointId: request.servicePointId,
          productId: productId,
        );
        if (baseRes case FailureResult(:final failure)) {
          return FailureResult(failure);
        }
        final baseStock = (baseRes as Success<PointStock?>).value;
        generalAvailableByProduct[productId] =
            (baseStock?.salesStock ?? Quantity.zero) +
            (baseStock?.warehouseStock ?? Quantity.zero);
      }
      final prevNeeded = generalShortfallByProduct[productId] ?? Quantity.zero;
      final nextNeeded = prevNeeded + neededFromGeneral;
      final generalAvail = generalAvailableByProduct[productId]!;
      if (generalAvail.compareTo(nextNeeded) < 0) {
        final productName = displayNames[entry.key] ?? 'el producto';
        return FailureResult(
          ValidationFailure(
            'Stock insuficiente en Venta, Bodega y General para $productName.',
          ),
        );
      }
      generalShortfallByProduct[productId] = nextNeeded;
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

/// Valida y traspasa existencias generales a una variante específica
/// (convirtiendo presentaciones a unidad base con aritmética exacta).
class AllocateGeneralStockToVariantUseCase {
  const AllocateGeneralStockToVariantUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<void>> call(AllocateGeneralStockRequest request) async {
    if (request.servicePointId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona un punto de servicio válido.'),
      );
    }
    if (!request.quantity.isPositive) {
      return const FailureResult(
        ValidationFailure('La cantidad a traspasar debe ser mayor a cero.'),
      );
    }

    late final Quantity baseQuantity;
    if (request.selectedPackage != null) {
      baseQuantity = Quantity(
        request.quantity.value *
            request.selectedPackage!.quantityPerPackage.value,
      );
    } else {
      baseQuantity = request.quantity;
    }

    if (!request.product.allowDecimals && !baseQuantity.value.isInteger) {
      return FailureResult(
        ValidationFailure(
          '${request.product.name} no permite decimales; ajusta la cantidad.',
        ),
      );
    }

    return _repository.allocateGeneralStockToVariant(
      AllocateGeneralStockRequest(
        servicePointId: request.servicePointId,
        product: request.product,
        targetVariant: request.targetVariant,
        sourceZone: request.sourceZone,
        destinationZone: request.destinationZone,
        quantity: baseQuantity,
        note: _normalizeNote(request.note),
        createdAt: request.createdAt,
      ),
    );
  }
}

/// Consolida todas las existencias de las variantes de un producto hacia su stock general.
class ConsolidateVariantsToGeneralUseCase {
  const ConsolidateVariantsToGeneralUseCase(this._repository);

  final InventoryRepository _repository;

  Future<Result<void>> call({
    required String servicePointId,
    required String productId,
    required DateTime createdAt,
  }) {
    if (servicePointId.trim().isEmpty) {
      return Future.value(
        const FailureResult(
          ValidationFailure('Selecciona un punto de servicio válido.'),
        ),
      );
    }
    return _repository.consolidateVariantsToGeneral(
      servicePointId: servicePointId,
      productId: productId,
      createdAt: createdAt,
    );
  }
}
