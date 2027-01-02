part of 'movements_dao.dart';

/// Operaciones de consolidación entre variantes y stock general separadas
/// para mantener `movements_dao.dart` dentro del límite de líneas por archivo.
extension MovementsDaoConsolidation on MovementsDao {
  /// Regresa todas las existencias de las variantes de un producto hacia su
  /// saldo general (`variantId == null`) conservando cada zona (Bodega → Bodega
  /// general, Venta → Venta general) mediante ajustes compensados en transacción.
  Future<void> consolidateVariantsToGeneral({
    required String servicePointId,
    required String productId,
    required DateTime createdAt,
  }) {
    return transaction(() async {
      final point = await (select(
        servicePoints,
      )..where((t) => t.id.equals(servicePointId))).getSingleOrNull();
      if (point == null) throw StateError('El punto de servicio no existe.');
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError(
          'No se puede registrar un movimiento en un punto cerrado.',
        );
      }

      final variantStocks =
          await (select(pointStocks)..where(
                (t) =>
                    t.servicePointId.equals(servicePointId) &
                    t.productId.equals(productId) &
                    t.variantId.isNotNull(),
              ))
              .get();

      final nonZero = variantStocks
          .where(
            (s) =>
                s.warehouseStockThousandths > 0 || s.salesStockThousandths > 0,
          )
          .toList(growable: false);
      if (nonZero.isEmpty) return;

      final variantLabels = <String, String>{};
      final allVariants = await attachedDatabase.variantsDao
          .getVariantsForProduct(productId);
      for (final v in allVariants) {
        variantLabels[v.id] = v.label;
      }

      final (:openSession, :openShift) = await _findOpenSessionAndShift(
        servicePointId,
      );
      final utcNow = createdAt.toUtc();
      var totalWarehouseMoved = 0;
      var totalSalesMoved = 0;

      for (final stock in nonZero) {
        final vId = stock.variantId!;
        final vLabel = variantLabels[vId];
        final wQty = stock.warehouseStockThousandths;
        final sQty = stock.salesStockThousandths;

        await (update(pointStocks)..where((t) => t.id.equals(stock.id))).write(
          const PointStocksCompanion(
            warehouseStockThousandths: Value(0),
            salesStockThousandths: Value(0),
          ),
        );

        if (wQty > 0) {
          totalWarehouseMoved += wQty;
          await into(movements).insert(
            MovementsCompanion.insert(
              servicePointId: servicePointId,
              productId: productId,
              variantId: Value(vId),
              variantLabel: Value(vLabel),
              sessionId: Value(openSession?.id),
              shiftId: Value(openShift?.id),
              type: MovementType.adjustment.dbValue,
              zone: StockZone.warehouse.dbValue,
              quantityThousandths: wQty,
              isPositive: const Value(false),
              note: const Value('Regresado a stock general'),
              createdAt: utcNow,
            ),
          );
        }
        if (sQty > 0) {
          totalSalesMoved += sQty;
          await into(movements).insert(
            MovementsCompanion.insert(
              servicePointId: servicePointId,
              productId: productId,
              variantId: Value(vId),
              variantLabel: Value(vLabel),
              sessionId: Value(openSession?.id),
              shiftId: Value(openShift?.id),
              type: MovementType.adjustment.dbValue,
              zone: StockZone.sales.dbValue,
              quantityThousandths: sQty,
              isPositive: const Value(false),
              note: const Value('Regresado a stock general'),
              createdAt: utcNow,
            ),
          );
        }
      }

      final baseStock = await _getOrCreatePointStock(
        servicePointId: servicePointId,
        productId: productId,
      );
      await (update(
        pointStocks,
      )..where((t) => t.id.equals(baseStock.id))).write(
        PointStocksCompanion(
          warehouseStockThousandths: Value(
            baseStock.warehouseStockThousandths + totalWarehouseMoved,
          ),
          salesStockThousandths: Value(
            baseStock.salesStockThousandths + totalSalesMoved,
          ),
        ),
      );

      if (totalWarehouseMoved > 0) {
        await into(movements).insert(
          MovementsCompanion.insert(
            servicePointId: servicePointId,
            productId: productId,
            sessionId: Value(openSession?.id),
            shiftId: Value(openShift?.id),
            type: MovementType.adjustment.dbValue,
            zone: StockZone.warehouse.dbValue,
            quantityThousandths: totalWarehouseMoved,
            isPositive: const Value(true),
            note: const Value('Consolidado desde variantes'),
            createdAt: utcNow,
          ),
        );
      }
      if (totalSalesMoved > 0) {
        await into(movements).insert(
          MovementsCompanion.insert(
            servicePointId: servicePointId,
            productId: productId,
            sessionId: Value(openSession?.id),
            shiftId: Value(openShift?.id),
            type: MovementType.adjustment.dbValue,
            zone: StockZone.sales.dbValue,
            quantityThousandths: totalSalesMoved,
            isPositive: const Value(true),
            note: const Value('Consolidado desde variantes'),
            createdAt: utcNow,
          ),
        );
      }
    });
  }

  /// Toma automáticamente [shortfall] milésimas desde el stock General del
  /// producto (priorizando Venta general y luego Bodega general) hacia la
  /// variante [variantId] en zona Venta dentro de una transacción de venta.
  Future<int> pullFromGeneralForSale({
    required String servicePointId,
    required String productId,
    required String variantId,
    required String? variantLabel,
    required int shortfall,
    required String? sessionId,
    required String? shiftId,
    required DateTime utcNow,
  }) async {
    if (shortfall <= 0) return 0;
    final baseStock = await _getOrCreatePointStock(
      servicePointId: servicePointId,
      productId: productId,
    );
    var remaining = shortfall;
    final fromGeneralSales = remaining <= baseStock.salesStockThousandths
        ? remaining
        : baseStock.salesStockThousandths;
    remaining -= fromGeneralSales;
    final fromGeneralWarehouse =
        remaining <= baseStock.warehouseStockThousandths
        ? remaining
        : baseStock.warehouseStockThousandths;
    final pulled = fromGeneralSales + fromGeneralWarehouse;
    if (pulled <= 0) return 0;

    await (update(pointStocks)..where((t) => t.id.equals(baseStock.id))).write(
      PointStocksCompanion(
        salesStockThousandths: Value(
          baseStock.salesStockThousandths - fromGeneralSales,
        ),
        warehouseStockThousandths: Value(
          baseStock.warehouseStockThousandths - fromGeneralWarehouse,
        ),
      ),
    );

    final labelSuffix = (variantLabel != null && variantLabel.isNotEmpty)
        ? ' ($variantLabel)'
        : '';
    if (fromGeneralSales > 0) {
      await into(movements).insert(
        MovementsCompanion.insert(
          servicePointId: servicePointId,
          productId: productId,
          sessionId: Value(sessionId),
          shiftId: Value(shiftId),
          type: MovementType.adjustment.dbValue,
          zone: StockZone.sales.dbValue,
          quantityThousandths: fromGeneralSales,
          isPositive: const Value(false),
          note: Value('Reparto automático por venta$labelSuffix'),
          createdAt: utcNow,
        ),
      );
    }
    if (fromGeneralWarehouse > 0) {
      await into(movements).insert(
        MovementsCompanion.insert(
          servicePointId: servicePointId,
          productId: productId,
          sessionId: Value(sessionId),
          shiftId: Value(shiftId),
          type: MovementType.adjustment.dbValue,
          zone: StockZone.warehouse.dbValue,
          quantityThousandths: fromGeneralWarehouse,
          isPositive: const Value(false),
          note: Value('Reparto automático por venta$labelSuffix'),
          createdAt: utcNow,
        ),
      );
    }
    await into(movements).insert(
      MovementsCompanion.insert(
        servicePointId: servicePointId,
        productId: productId,
        variantId: Value(variantId),
        variantLabel: Value(variantLabel),
        sessionId: Value(sessionId),
        shiftId: Value(shiftId),
        type: MovementType.adjustment.dbValue,
        zone: StockZone.sales.dbValue,
        quantityThousandths: pulled,
        isPositive: const Value(true),
        note: const Value('Recibido desde stock general por venta'),
        createdAt: utcNow,
      ),
    );
    return pulled;
  }

  /// Resuelve faltantes de Venta en cascada: Bodega propia -> Venta general -> Bodega general.
  Future<({int warehouse, int sales})> fulfillSaleShortfall({
    required String servicePointId,
    required RecordSaleLineDaoParams line,
    required int currentWarehouse,
    required int currentSales,
    required String? sessionId,
    required String? shiftId,
    required DateTime utcNow,
  }) async {
    var warehouse = currentWarehouse;
    var sales = currentSales;
    var shortfall = line.quantityThousandths - sales;

    final fromOwnWarehouse = shortfall <= warehouse ? shortfall : warehouse;
    if (fromOwnWarehouse > 0) {
      warehouse -= fromOwnWarehouse;
      sales += fromOwnWarehouse;
      shortfall -= fromOwnWarehouse;
      await into(movements).insert(
        MovementsCompanion.insert(
          servicePointId: servicePointId,
          productId: line.productId,
          variantId: Value(line.variantId),
          variantLabel: Value(line.variantLabel),
          sessionId: Value(sessionId),
          shiftId: Value(shiftId),
          type: MovementType.transferToSales.dbValue,
          zone: StockZone.sales.dbValue,
          quantityThousandths: fromOwnWarehouse,
          isPositive: const Value(true),
          note: const Value('Traspaso automático por venta'),
          createdAt: utcNow,
        ),
      );
    }

    if (shortfall > 0 && line.stockVariantId != null) {
      final pulled = await pullFromGeneralForSale(
        servicePointId: servicePointId,
        productId: line.productId,
        variantId: line.stockVariantId!,
        variantLabel: line.variantLabel,
        shortfall: shortfall,
        sessionId: sessionId,
        shiftId: shiftId,
        utcNow: utcNow,
      );
      sales += pulled;
      shortfall -= pulled;
    }

    if (shortfall > 0) {
      throw StateError(
        'Stock insuficiente en Venta y Bodega para este movimiento.',
      );
    }
    return (warehouse: warehouse, sales: sales);
  }
}
