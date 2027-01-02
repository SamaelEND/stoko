import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/money_mapper.dart';
import '../../../../core/database/converters/quantity_mapper.dart';
import '../../../../core/database/daos/movements_dao.dart';
import '../../domain/entities/movement.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/point_stock.dart';
import '../../domain/entities/stock_zone.dart';
import '../../domain/repositories/inventory_repository.dart';

/// Mappers puros entre filas Drift (`*Data`), `*DaoParams` y Entities de inventario.
abstract final class InventoryMappers {
  static PointStock pointStockFromData(PointStockData data) {
    return PointStock(
      id: data.id,
      servicePointId: data.servicePointId,
      productId: data.productId,
      warehouseStock: QuantityMapper.fromThousandths(
        data.warehouseStockThousandths,
      ),
      salesStock: QuantityMapper.fromThousandths(data.salesStockThousandths),
    );
  }

  static Movement movementFromData(MovementData data) {
    return Movement(
      id: data.id,
      servicePointId: data.servicePointId,
      productId: data.productId,
      variantId: data.variantId,
      variantLabel: data.variantLabel,
      personId: data.personId,
      sessionId: data.sessionId,
      shiftId: data.shiftId,
      type: MovementType.fromDbValue(data.type),
      zone: StockZone.fromDbValue(data.zone),
      quantity: QuantityMapper.fromThousandths(data.quantityThousandths),
      isPositive: data.isPositive,
      totalCost: data.totalCostCents == null
          ? null
          : MoneyMapper.fromCents(data.totalCostCents!),
      note: data.note,
      createdAt: data.createdAt,
    );
  }

  static RecordSaleDaoParams toRecordSaleDaoParams(RecordSaleParams params) {
    return RecordSaleDaoParams(
      servicePointId: params.servicePointId,
      personId: params.personId,
      lines: params.lines
          .map(
            (line) => RecordSaleLineDaoParams(
              productId: line.productId,
              variantId: line.variantId,
              variantLabel: line.variantLabel,
              stockVariantId: line.stockVariantId,
              quantityThousandths: QuantityMapper.toThousandths(line.quantity),
              totalCostCents: MoneyMapper.toCents(line.totalCost),
            ),
          )
          .toList(growable: false),
      note: params.note,
      createdAt: params.createdAt,
    );
  }

  static RecordMovementDaoParams toRecordDaoParams(
    RecordMovementParams params,
  ) {
    return RecordMovementDaoParams(
      servicePointId: params.servicePointId,
      productId: params.productId,
      variantId: params.variantId,
      variantLabel: params.variantLabel,
      stockVariantId: params.stockVariantId,
      personId: params.personId,
      type: params.type,
      zone: params.zone,
      quantityThousandths: QuantityMapper.toThousandths(params.quantity),
      isPositive: params.isPositive,
      sendToWaste: params.sendToWaste,
      totalCostCents: params.totalCost == null
          ? null
          : MoneyMapper.toCents(params.totalCost!),
      note: params.note,
      createdAt: params.createdAt,
    );
  }
}
