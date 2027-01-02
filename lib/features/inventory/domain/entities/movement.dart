import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import 'movement_type.dart';
import 'stock_zone.dart';

/// Registro inmutable de un movimiento de inventario dentro de un punto.
final class Movement extends Equatable {
  const Movement({
    required this.id,
    required this.servicePointId,
    required this.productId,
    this.variantId,
    this.variantLabel,
    this.personId,
    this.sessionId,
    this.shiftId,
    required this.type,
    required this.zone,
    required this.quantity,
    this.isPositive = true,
    this.totalCost,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String servicePointId;
  final String productId;
  final String? variantId;
  final String? variantLabel;
  final String? personId;
  final String? sessionId;
  final String? shiftId;
  final MovementType type;
  final StockZone zone;
  final Quantity quantity;

  /// Solo distingue suma o resta en ajustes manuales.
  final bool isPositive;
  final Money? totalCost;
  final String? note;
  final DateTime createdAt;

  Movement copyWith({
    String? id,
    String? servicePointId,
    String? productId,
    String? variantId,
    String? variantLabel,
    String? personId,
    bool clearPersonId = false,
    String? sessionId,
    bool clearSessionId = false,
    String? shiftId,
    bool clearShiftId = false,
    MovementType? type,
    StockZone? zone,
    Quantity? quantity,
    bool? isPositive,
    Money? totalCost,
    bool clearTotalCost = false,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return Movement(
      id: id ?? this.id,
      servicePointId: servicePointId ?? this.servicePointId,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      variantLabel: variantLabel ?? this.variantLabel,
      personId: clearPersonId ? null : (personId ?? this.personId),
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      shiftId: clearShiftId ? null : (shiftId ?? this.shiftId),
      type: type ?? this.type,
      zone: zone ?? this.zone,
      quantity: quantity ?? this.quantity,
      isPositive: isPositive ?? this.isPositive,
      totalCost: clearTotalCost ? null : (totalCost ?? this.totalCost),
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    servicePointId,
    productId,
    variantId,
    variantLabel,
    personId,
    sessionId,
    shiftId,
    type,
    zone,
    quantity,
    isPositive,
    totalCost,
    note,
    createdAt,
  ];
}
