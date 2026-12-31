import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/product.dart';
import '../../../catalogs/domain/entities/product_package.dart';
import '../entities/inventory_item.dart';
import '../entities/movement.dart';
import '../entities/movement_type.dart';
import '../entities/point_stock.dart';
import '../entities/stock_zone.dart';

/// Parámetros de persistencia de un movimiento (cantidad ya convertida a unidad base).
final class RecordMovementParams extends Equatable {
  const RecordMovementParams({
    required this.servicePointId,
    required this.productId,
    this.personId,
    required this.type,
    required this.zone,
    required this.quantity,
    this.isPositive = true,
    this.sendToWaste = false,
    this.totalCost,
    this.note,
    required this.createdAt,
  });

  final int servicePointId;
  final int productId;
  final int? personId;
  final MovementType type;
  final StockZone zone;
  final Quantity quantity;
  final bool isPositive;
  final bool sendToWaste;
  final Money? totalCost;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    servicePointId,
    productId,
    personId,
    type,
    zone,
    quantity,
    isPositive,
    sendToWaste,
    totalCost,
    note,
    createdAt,
  ];
}

/// Solicitud de negocio para registrar un movimiento (admite captura en empaque o unidad base).
final class RegisterMovementRequest extends Equatable {
  const RegisterMovementRequest({
    required this.servicePointId,
    required this.product,
    this.personId,
    required this.type,
    required this.zone,
    required this.inputQuantity,
    this.usePackage = false,
    this.selectedPackage,
    this.isPositive = true,
    this.sendToWaste = false,
    this.totalCost,
    this.note,
    required this.createdAt,
  });

  final int servicePointId;
  final Product product;
  final int? personId;
  final MovementType type;
  final StockZone zone;
  final Quantity inputQuantity;
  final bool usePackage;
  final ProductPackage? selectedPackage;
  final bool isPositive;
  final bool sendToWaste;
  final Money? totalCost;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    servicePointId,
    product,
    personId,
    type,
    zone,
    inputQuantity,
    usePackage,
    selectedPackage,
    isPositive,
    sendToWaste,
    totalCost,
    note,
    createdAt,
  ];
}

/// Solicitud de conteo físico rápido sobre Bodega o Venta.
final class PhysicalCountRequest extends Equatable {
  const PhysicalCountRequest({
    required this.servicePointId,
    required this.product,
    required this.zone,
    required this.countedQuantity,
    this.recordShortageAsWaste = false,
    this.note,
    required this.createdAt,
  });

  final int servicePointId;
  final Product product;
  final StockZone zone;
  final Quantity countedQuantity;
  final bool recordShortageAsWaste;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    servicePointId,
    product,
    zone,
    countedQuantity,
    recordShortageAsWaste,
    note,
    createdAt,
  ];
}

/// Contrato puro del dominio para el motor de inventario y movimientos.
abstract interface class InventoryRepository {
  Future<Result<List<InventoryItem>>> getPointInventory(int servicePointId);

  Future<Result<PointStock?>> getProductStock({
    required int servicePointId,
    required int productId,
  });

  Future<Result<List<Movement>>> getRecentMovements(
    int servicePointId, {
    int limit = 30,
  });

  Future<Result<Movement>> recordMovement(RecordMovementParams params);

  Future<Result<Movement>> voidMovement(
    int movementId, {
    String? reason,
    Quantity? quantity,
    bool sendToWaste = false,
  });
}
