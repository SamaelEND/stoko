import 'package:drift/native.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/quantity_mapper.dart';
import '../../../../core/database/daos/catalogs_dao.dart';
import '../../../../core/database/daos/movements_dao.dart';
import '../../../../core/database/daos/service_points_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/data/models/catalog_mappers.dart';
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
    int servicePointId,
  ) async {
    try {
      final (
        products,
        categories,
        stocks,
        allPackages,
        catalogPackages,
      ) = await (
        _catalogsDao.getProducts(),
        _catalogsDao.getCategories(),
        _servicePointsDao.getStocksByServicePoint(servicePointId),
        _catalogsDao.getAllProductPackages(),
        _catalogsDao.getPackages(),
      ).wait;
      final packageNamesById = <int, String>{
        for (final pkg in catalogPackages) pkg.id: pkg.name,
      };

      final categoryNames = <int, String>{
        for (final category in categories) category.id: category.name,
      };
      final stocksByProduct = <int, PointStockData>{
        for (final stock in stocks) stock.productId: stock,
      };
      final packagesByProduct = <int, List<ProductPackageData>>{};
      for (final pkg in allPackages) {
        packagesByProduct.putIfAbsent(pkg.productId, () => []).add(pkg);
      }

      // Incluye productos activos y cualquier producto inactivo que ya tenga registro de stock en el punto.
      final visibleProducts = products.where(
        (productData) =>
            productData.isActive || stocksByProduct.containsKey(productData.id),
      );

      final items = visibleProducts
          .map((productData) {
            final stock = stocksByProduct[productData.id];
            return InventoryItem(
              product: CatalogMappers.productFromData(
                productData,
                packageRows: packagesByProduct[productData.id] ?? const [],
                packageNamesById: packageNamesById,
              ),
              categoryName:
                  categoryNames[productData.categoryId] ?? 'Sin categoría',
              warehouseStock: stock == null
                  ? Quantity.zero
                  : QuantityMapper.fromThousandths(
                      stock.warehouseStockThousandths,
                    ),
              salesStock: stock == null
                  ? Quantity.zero
                  : QuantityMapper.fromThousandths(stock.salesStockThousandths),
              hasPointStock: stock != null,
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
    required int servicePointId,
    required int productId,
  }) async {
    try {
      final row = await _servicePointsDao.getProductStock(
        servicePointId: servicePointId,
        productId: productId,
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
    int servicePointId, {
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
