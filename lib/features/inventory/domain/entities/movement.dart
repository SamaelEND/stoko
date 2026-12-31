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
    this.personId,
    this.sessionId,
    required this.type,
    required this.zone,
    required this.quantity,
    this.isPositive = true,
    this.totalCost,
    this.note,
    this.isVoided = false,
    required this.createdAt,
  });

  final int id;
  final int servicePointId;
  final int productId;
  final int? personId;
  final int? sessionId;
  final MovementType type;
  final StockZone zone;
  final Quantity quantity;

  /// Solo distingue suma o resta en ajustes manuales o por conteo físico.
  final bool isPositive;
  final Money? totalCost;
  final String? note;
  final bool isVoided;
  final DateTime createdAt;

  Movement copyWith({
    int? id,
    int? servicePointId,
    int? productId,
    int? personId,
    bool clearPersonId = false,
    int? sessionId,
    bool clearSessionId = false,
    MovementType? type,
    StockZone? zone,
    Quantity? quantity,
    bool? isPositive,
    Money? totalCost,
    bool clearTotalCost = false,
    String? note,
    bool clearNote = false,
    bool? isVoided,
    DateTime? createdAt,
  }) {
    return Movement(
      id: id ?? this.id,
      servicePointId: servicePointId ?? this.servicePointId,
      productId: productId ?? this.productId,
      personId: clearPersonId ? null : (personId ?? this.personId),
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      type: type ?? this.type,
      zone: zone ?? this.zone,
      quantity: quantity ?? this.quantity,
      isPositive: isPositive ?? this.isPositive,
      totalCost: clearTotalCost ? null : (totalCost ?? this.totalCost),
      note: clearNote ? null : (note ?? this.note),
      isVoided: isVoided ?? this.isVoided,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    servicePointId,
    productId,
    personId,
    sessionId,
    type,
    zone,
    quantity,
    isPositive,
    totalCost,
    note,
    isVoided,
    createdAt,
  ];
}
