import 'package:equatable/equatable.dart';

import '../../../features/inventory/domain/entities/movement_type.dart';
import '../../../features/inventory/domain/entities/stock_zone.dart';

final class RecordMovementDaoParams extends Equatable {
  const RecordMovementDaoParams({
    required this.servicePointId,
    required this.productId,
    this.variantId,
    this.variantLabel,
    this.stockVariantId,
    this.personId,
    required this.type,
    required this.zone,
    required this.quantityThousandths,
    this.isPositive = true,
    this.sendToWaste = false,
    this.totalCostCents,
    this.note,
    required this.createdAt,
  });

  final String servicePointId;
  final String productId;
  final String? variantId;
  final String? variantLabel;

  /// ID de variante usado para consultar/actualizar `point_stocks` (`null` si el
  /// stock se controla a nivel de producto base).
  final String? stockVariantId;
  final String? personId;
  final MovementType type;
  final StockZone zone;
  final int quantityThousandths;
  final bool isPositive;
  final bool sendToWaste;
  final int? totalCostCents;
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
    quantityThousandths,
    isPositive,
    sendToWaste,
    totalCostCents,
    note,
    createdAt,
  ];
}

final class RecordSaleLineDaoParams extends Equatable {
  const RecordSaleLineDaoParams({
    required this.productId,
    this.variantId,
    this.variantLabel,
    this.stockVariantId,
    required this.quantityThousandths,
    required this.totalCostCents,
  });

  final String productId;
  final String? variantId;
  final String? variantLabel;
  final String? stockVariantId;
  final int quantityThousandths;
  final int totalCostCents;

  @override
  List<Object?> get props => [
    productId,
    variantId,
    variantLabel,
    stockVariantId,
    quantityThousandths,
    totalCostCents,
  ];
}

final class RecordSaleDaoParams extends Equatable {
  const RecordSaleDaoParams({
    required this.servicePointId,
    this.personId,
    required this.lines,
    this.note,
    required this.createdAt,
  });

  final String servicePointId;
  final String? personId;
  final List<RecordSaleLineDaoParams> lines;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [servicePointId, personId, lines, note, createdAt];
}

final class MovementFilterDaoParams extends Equatable {
  const MovementFilterDaoParams({
    required this.servicePointId,
    this.productId,
    this.personId,
    this.sessionId,
    this.shiftId,
    this.onlyWithoutSession = false,
    this.type,
    this.fromDate,
    this.toDate,
    this.limit,
  });

  final String servicePointId;
  final String? productId;
  final String? personId;
  final String? sessionId;
  final String? shiftId;
  final bool onlyWithoutSession;
  final MovementType? type;
  final DateTime? fromDate;
  final DateTime? toDate;
  final int? limit;

  @override
  List<Object?> get props => [
    servicePointId,
    productId,
    personId,
    sessionId,
    shiftId,
    onlyWithoutSession,
    type,
    fromDate,
    toDate,
    limit,
  ];
}

final class AllocateGeneralStockToVariantDaoParams extends Equatable {
  const AllocateGeneralStockToVariantDaoParams({
    required this.servicePointId,
    required this.productId,
    required this.targetVariantId,
    required this.targetVariantLabel,
    required this.sourceZone,
    required this.destinationZone,
    required this.quantityThousandths,
    this.note,
    required this.createdAt,
  });

  final String servicePointId;
  final String productId;
  final String targetVariantId;
  final String targetVariantLabel;
  final StockZone sourceZone;
  final StockZone destinationZone;
  final int quantityThousandths;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    servicePointId,
    productId,
    targetVariantId,
    targetVariantLabel,
    sourceZone,
    destinationZone,
    quantityThousandths,
    note,
    createdAt,
  ];
}
