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

/// Línea ya validada de una venta múltiple lista para persistirse.
final class RecordSaleLineParams extends Equatable {
  const RecordSaleLineParams({
    required this.productId,
    required this.quantity,
    required this.totalCost,
  });

  final int productId;
  final Quantity quantity;
  final Money totalCost;

  @override
  List<Object?> get props => [productId, quantity, totalCost];
}

/// Parámetros transaccionales para registrar una venta con varias líneas.
final class RecordSaleParams extends Equatable {
  const RecordSaleParams({
    required this.servicePointId,
    this.personId,
    required this.lines,
    this.note,
    required this.createdAt,
  });

  final int servicePointId;
  final int? personId;
  final List<RecordSaleLineParams> lines;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [servicePointId, personId, lines, note, createdAt];
}

/// Línea de carrito solicitada para registrar una venta (precio unitario de catálogo).
final class RegisterSaleLineRequest extends Equatable {
  const RegisterSaleLineRequest({
    required this.product,
    required this.quantity,
    required this.unitPrice,
  });

  final Product product;
  final Quantity quantity;
  final Money unitPrice;

  @override
  List<Object?> get props => [product, quantity, unitPrice];
}

/// Solicitud de negocio para registrar una venta completa desde el carrito.
final class RegisterSaleRequest extends Equatable {
  const RegisterSaleRequest({
    required this.servicePointId,
    this.personId,
    required this.lines,
    this.note,
    required this.createdAt,
  });

  final int servicePointId;
  final int? personId;
  final List<RegisterSaleLineRequest> lines;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [servicePointId, personId, lines, note, createdAt];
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

  Future<Result<List<Movement>>> recordSale(RecordSaleParams params);
}
