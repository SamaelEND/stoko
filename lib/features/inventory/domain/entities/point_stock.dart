import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';

/// Saldo actual de un producto dividido en bodega y venta para un punto.
final class PointStock extends Equatable {
  const PointStock({
    required this.id,
    required this.servicePointId,
    required this.productId,
    required this.warehouseStock,
    required this.salesStock,
  });

  final String id;
  final String servicePointId;
  final String productId;
  final Quantity warehouseStock;
  final Quantity salesStock;

  Quantity get totalStock => warehouseStock + salesStock;

  PointStock copyWith({
    String? id,
    String? servicePointId,
    String? productId,
    Quantity? warehouseStock,
    Quantity? salesStock,
  }) {
    return PointStock(
      id: id ?? this.id,
      servicePointId: servicePointId ?? this.servicePointId,
      productId: productId ?? this.productId,
      warehouseStock: warehouseStock ?? this.warehouseStock,
      salesStock: salesStock ?? this.salesStock,
    );
  }

  @override
  List<Object?> get props => [
    id,
    servicePointId,
    productId,
    warehouseStock,
    salesStock,
  ];
}
