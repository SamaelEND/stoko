import 'package:drift/native.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/quantity_mapper.dart';
import '../../../../core/database/daos/catalogs_dao.dart';
import '../../../../core/database/daos/movements_dao.dart';
import '../../../../core/database/daos/service_points_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/value_objects/quantity.dart';
import '../models/catalog_mappers.dart';
import '../models/variant_mappers.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement.dart';
import '../../domain/entities/point_stock.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../models/inventory_mappers.dart';

/// Implementación local de [InventoryRepository] respaldada por DAOs transaccionales de Drift.
class InventoryRepositoryImpl implements InventoryRepository {
  const InventoryRepositoryImpl({
    required this._movementsDao,
    required this._servicePointsDao,
    required this._catalogsDao,
  });

  final MovementsDao _movementsDao;
  final ServicePointsDao _servicePointsDao;
  final CatalogsDao _catalogsDao;

  @override
  Future<Result<List<InventoryItem>>> getPointInventory(
    String servicePointId,
  ) async {
    try {
      final variantsDao = _catalogsDao.attachedDatabase.variantsDao;
      final (
        products,
        categories,
        stocks,
        allPackages,
        catalogPackages,
        variantsByProduct,
        optionalAttrsByProduct,
      ) = await (
        _catalogsDao.getProducts(),
        _catalogsDao.getCategories(),
        _servicePointsDao.getStocksByServicePoint(servicePointId),
        _catalogsDao.getAllProductPackages(),
        _catalogsDao.getPackages(),
        VariantMappers.loadVariantsByProduct(variantsDao),
        VariantMappers.loadOptionalAttributeIdsByProduct(variantsDao),
      ).wait;
      final packageNamesById = <String, String>{
        for (final pkg in catalogPackages) pkg.id: pkg.name,
      };

      final categoryNames = <String, String>{
        for (final category in categories) category.id: category.name,
      };
      final baseStockByProduct = <String, PointStockData>{};
      final variantStocksByProduct =
          <String, Map<String, VariantStockBalance>>{};
      final productsWithAnyStock = <String>{};
      for (final stock in stocks) {
        productsWithAnyStock.add(stock.productId);
        if (stock.variantId == null) {
          baseStockByProduct[stock.productId] = stock;
        } else {
          variantStocksByProduct.putIfAbsent(
            stock.productId,
            () => {},
          )[stock.variantId!] = VariantStockBalance(
            warehouseStock: QuantityMapper.fromThousandths(
              stock.warehouseStockThousandths,
            ),
            salesStock: QuantityMapper.fromThousandths(
              stock.salesStockThousandths,
            ),
          );
        }
      }
      final packagesByProduct = <String, List<ProductPackageData>>{};
      for (final pkg in allPackages) {
        packagesByProduct.putIfAbsent(pkg.productId, () => []).add(pkg);
      }

      // Incluye productos activos y cualquier producto inactivo que ya tenga registro de stock en el punto.
      final visibleProducts = products.where(
        (productData) =>
            productData.isActive ||
            productsWithAnyStock.contains(productData.id),
      );

      final items = visibleProducts
          .map((productData) {
            final variantMap =
                variantStocksByProduct[productData.id] ?? const {};
            final baseStock = baseStockByProduct[productData.id];
            final baseWarehouse = baseStock == null
                ? Quantity.zero
                : QuantityMapper.fromThousandths(
                    baseStock.warehouseStockThousandths,
                  );
            final baseSales = baseStock == null
                ? Quantity.zero
                : QuantityMapper.fromThousandths(
                    baseStock.salesStockThousandths,
                  );
            // Suma siempre el saldo general más todas las variantes del producto
            // para que Existencias y Corte coincidan al 100%.
            var warehouseTotal = baseWarehouse;
            var salesTotal = baseSales;
            for (final balance in variantMap.values) {
              warehouseTotal = warehouseTotal + balance.warehouseStock;
              salesTotal = salesTotal + balance.salesStock;
            }
            return InventoryItem(
              product: CatalogMappers.productFromData(
                productData,
                packageRows: packagesByProduct[productData.id] ?? const [],
                packageNamesById: packageNamesById,
                variants: variantsByProduct[productData.id] ?? const [],
                optionalAttributeIds:
                    optionalAttrsByProduct[productData.id] ?? const [],
              ),
              categoryName:
                  categoryNames[productData.categoryId] ?? 'Sin categoría',
              warehouseStock: warehouseTotal,
              salesStock: salesTotal,
              hasPointStock: productsWithAnyStock.contains(productData.id),
              variantStocks: variantMap,
              baseWarehouseStock: baseWarehouse,
              baseSalesStock: baseSales,
            );
          })
          .toList(growable: false);

      return Success(items);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<PointStock?>> getProductStock({
    required String servicePointId,
    required String productId,
    String? variantId,
  }) async {
    try {
      final row = await _servicePointsDao.getProductStock(
        servicePointId: servicePointId,
        productId: productId,
        variantId: variantId,
      );
      return Success(
        row == null ? null : InventoryMappers.pointStockFromData(row),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<Movement>>> getRecentMovements(
    String servicePointId, {
    int limit = 30,
  }) async {
    try {
      final rows = await _movementsDao.getMovements(
        MovementFilterDaoParams(servicePointId: servicePointId, limit: limit),
      );
      return Success(
        rows.map(InventoryMappers.movementFromData).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<Movement>> recordMovement(RecordMovementParams params) async {
    try {
      final created = await _movementsDao.recordMovement(
        InventoryMappers.toRecordDaoParams(params),
      );
      return Success(InventoryMappers.movementFromData(created));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<Movement>>> recordSale(RecordSaleParams params) async {
    try {
      final created = await _movementsDao.recordSale(
        InventoryMappers.toRecordSaleDaoParams(params),
      );
      return Success(
        created.map(InventoryMappers.movementFromData).toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<void>> allocateGeneralStockToVariant(
    AllocateGeneralStockRequest request,
  ) async {
    try {
      await _movementsDao.allocateGeneralStockToVariant(
        AllocateGeneralStockToVariantDaoParams(
          servicePointId: request.servicePointId,
          productId: request.product.id,
          targetVariantId: request.targetVariant.id,
          targetVariantLabel: request.targetVariant.label,
          sourceZone: request.sourceZone,
          destinationZone: request.destinationZone,
          quantityThousandths: QuantityMapper.toThousandths(request.quantity),
          note: request.note,
          createdAt: request.createdAt,
        ),
      );
      return const Success(null);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<void>> consolidateVariantsToGeneral({
    required String servicePointId,
    required String productId,
    required DateTime createdAt,
  }) async {
    try {
      await _movementsDao.consolidateVariantsToGeneral(
        servicePointId: servicePointId,
        productId: productId,
        createdAt: createdAt,
      );
      return const Success(null);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  Failure _mapError(Object error) {
    if (error is StateError) {
      return ValidationFailure(error.message);
    }
    if (error is ArgumentError) {
      return ValidationFailure(error.message?.toString() ?? 'Datos inválidos.');
    }
    if (error is SqliteException) {
      return DatabaseFailure('Error de base de datos: ${error.message}');
    }
    return UnexpectedFailure('Ocurrió un error inesperado: $error');
  }
}
