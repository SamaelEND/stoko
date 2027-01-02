import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../entities/product.dart';
import '../entities/product_package.dart';
import '../entities/product_variant.dart';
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
    this.variantId,
    this.variantLabel,
    this.stockVariantId,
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

  final String servicePointId;
  final String productId;
  final String? variantId;
  final String? variantLabel;
  final String? stockVariantId;
  final String? personId;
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
    variantId,
    variantLabel,
    stockVariantId,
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
    this.variantId,
    this.variantLabel,
    this.stockVariantId,
    required this.quantity,
    required this.totalCost,
  });

  final String productId;
  final String? variantId;
  final String? variantLabel;
  final String? stockVariantId;
  final Quantity quantity;
  final Money totalCost;

  @override
  List<Object?> get props => [
    productId,
    variantId,
    variantLabel,
    stockVariantId,
    quantity,
    totalCost,
  ];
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

  final String servicePointId;
  final String? personId;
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
    this.variant,
    this.variantLabel,
    required this.quantity,
    required this.unitPrice,
  });

  final Product product;
  final ProductVariant? variant;
  final String? variantLabel;
  final Quantity quantity;
  final Money unitPrice;

  @override
  List<Object?> get props => [
    product,
    variant,
    variantLabel,
    quantity,
    unitPrice,
  ];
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

  final String servicePointId;
  final String? personId;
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
    this.variant,
    this.variantLabel,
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

  final String servicePointId;
  final Product product;
  final ProductVariant? variant;
  final String? variantLabel;
  final String? personId;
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
    variant,
    variantLabel,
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

  final String servicePointId;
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

/// Solicitud de negocio para traspasar existencias generales a una variante
/// (admite captura por presentación/empaque y zona origen/destino independientes).
final class AllocateGeneralStockRequest extends Equatable {
  const AllocateGeneralStockRequest({
    required this.servicePointId,
    required this.product,
    required this.targetVariant,
    required this.sourceZone,
    required this.destinationZone,
    required this.quantity,
    this.selectedPackage,
    this.note,
    required this.createdAt,
  });

  final String servicePointId;
  final Product product;
  final ProductVariant targetVariant;
  final StockZone sourceZone;
  final StockZone destinationZone;
  final Quantity quantity;
  final ProductPackage? selectedPackage;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    servicePointId,
    product,
    targetVariant,
    sourceZone,
    destinationZone,
    quantity,
    selectedPackage,
    note,
    createdAt,
  ];
}

/// Contrato puro del dominio para el motor de inventario y movimientos.
abstract interface class InventoryRepository {
  Future<Result<List<InventoryItem>>> getPointInventory(String servicePointId);

  Future<Result<PointStock?>> getProductStock({
    required String servicePointId,
    required String productId,
    String? variantId,
  });

  Future<Result<List<Movement>>> getRecentMovements(
    String servicePointId, {
    int limit = 30,
  });

  Future<Result<Movement>> recordMovement(RecordMovementParams params);

  Future<Result<List<Movement>>> recordSale(RecordSaleParams params);

  Future<Result<void>> allocateGeneralStockToVariant(
    AllocateGeneralStockRequest request,
  );

  Future<Result<void>> consolidateVariantsToGeneral({
    required String servicePointId,
    required String productId,
    required DateTime createdAt,
  });
}
