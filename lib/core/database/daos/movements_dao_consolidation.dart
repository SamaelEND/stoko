part of 'movements_dao.dart';

/// Operaciones de consolidación entre variantes y stock general separadas
/// para mantener `movements_dao.dart` dentro del límite de líneas por archivo.
extension MovementsDaoConsolidation on MovementsDao {
  /// Regresa todas las existencias de las variantes de un producto hacia su
  /// saldo general (`variantId == null`) conservando cada zona (Bodega → Bodega
  /// general, Venta → Venta general) mediante ajustes compensados en transacción.
  Future<void> consolidateVariantsToGeneral({
    required int servicePointId,
    required int productId,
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

      final variantLabels = <int, String>{};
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
}
