import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/quantity_mapper.dart';
import '../../../../core/database/daos/service_points_dao.dart';
import '../../../inventory/data/models/catalog_mappers.dart';
import '../../domain/entities/carry_over_mode.dart';
import '../../domain/entities/service_point.dart';
import '../../domain/entities/service_point_status.dart';
import '../../domain/entities/work_session.dart';
import '../../domain/entities/work_shift.dart';

/// Mappers puros y cálculo exacto en milésimas de las 3 modalidades de continuidad.
abstract final class ServicePointMappers {
  static ServicePoint fromData(ServicePointData data) {
    return ServicePoint(
      id: data.id,
      name: data.name,
      startDate: data.startDate,
      endDate: data.endDate,
      status: ServicePointStatus.fromDbValue(data.status),
      timezone: data.timezone,
      originPointId: data.originPointId,
    );
  }

  static WorkSession workSessionFromData(WorkSessionData data) {
    return WorkSession(
      id: data.id,
      servicePointId: data.servicePointId,
      description: data.description,
      openedAt: data.openedAt,
      closedAt: data.closedAt,
    );
  }

  static WorkShift workShiftFromData(WorkShiftData data) {
    return WorkShift(
      id: data.id,
      sessionId: data.sessionId,
      personId: data.personId,
      label: data.label,
      openedAt: data.openedAt,
      closedAt: data.closedAt,
    );
  }

  /// Construye candidatos de arrastre filtrando únicamente productos con saldo positivo.
  static List<CarryOverCandidate> buildCandidates({
    required List<PointStockData> stocks,
    required Map<String, ProductData> productsById,
  }) {
    final candidates = <CarryOverCandidate>[];
    for (final stock in stocks) {
      final warehouse = stock.warehouseStockThousandths;
      final sales = stock.salesStockThousandths;
      if (warehouse <= 0 && sales <= 0) continue;
      final productData = productsById[stock.productId];
      if (productData == null) continue;
      candidates.add(
        CarryOverCandidate(
          product: CatalogMappers.productFromData(productData),
          warehouseStock: QuantityMapper.fromThousandths(
            warehouse > 0 ? warehouse : 0,
          ),
          salesStock: QuantityMapper.fromThousandths(sales > 0 ? sales : 0),
        ),
      );
    }
    candidates.sort(
      (a, b) =>
          a.product.name.toLowerCase().compareTo(b.product.name.toLowerCase()),
    );
    return candidates;
  }

  /// Convierte saldos del punto origen según la modalidad elegida y los productos seleccionados.
  static List<CarryOverStockDaoItem> buildCarryOverItems({
    required CarryOverMode mode,
    required List<PointStockData> originStocks,
    required Set<String> selectedProductIds,
  }) {
    if (mode == CarryOverMode.startEmpty || selectedProductIds.isEmpty) {
      return const [];
    }

    final items = <CarryOverStockDaoItem>[];
    for (final stock in originStocks) {
      if (!selectedProductIds.contains(stock.productId)) continue;
      final warehouse = stock.warehouseStockThousandths > 0
          ? stock.warehouseStockThousandths
          : 0;
      final sales = stock.salesStockThousandths > 0
          ? stock.salesStockThousandths
          : 0;
      if (warehouse == 0 && sales == 0) continue;

      switch (mode) {
        case CarryOverMode.startEmpty:
          break;
        case CarryOverMode.allToWarehouse:
          items.add(
            CarryOverStockDaoItem(
              productId: stock.productId,
              warehouseStockThousandths: warehouse + sales,
              salesStockThousandths: 0,
            ),
          );
        case CarryOverMode.keepDistribution:
          items.add(
            CarryOverStockDaoItem(
              productId: stock.productId,
              warehouseStockThousandths: warehouse,
              salesStockThousandths: sales,
            ),
          );
      }
    }
    return items;
  }
}
