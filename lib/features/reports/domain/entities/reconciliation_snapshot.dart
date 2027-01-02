import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';

/// Alcance del conteo físico en un corte: total (bodega + venta), solo bodega o solo venta.
enum ReconciliationCountTarget {
  total('TOTAL', 'Total'),
  warehouse('WAREHOUSE', 'Bodega'),
  sales('SALES', 'Venta');

  const ReconciliationCountTarget(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ReconciliationCountTarget fromDbValue(String value) {
    return switch (value.toUpperCase()) {
      'WAREHOUSE' => ReconciliationCountTarget.warehouse,
      'SALES' => ReconciliationCountTarget.sales,
      _ => ReconciliationCountTarget.total,
    };
  }
}

/// Registro histórico inmutable de un corte de auditoría (por producto o categoría).
final class ReconciliationSnapshot extends Equatable {
  const ReconciliationSnapshot({
    required this.id,
    required this.servicePointId,
    this.categoryId,
    this.productId,
    this.countTarget = ReconciliationCountTarget.total,
    required this.scopeLabel,
    required this.baseUnit,
    this.allowDecimals = false,
    required this.entries,
    required this.sales,
    required this.otherOut,
    required this.expectedWarehouse,
    required this.expectedSales,
    required this.manualCount,
    required this.difference,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String servicePointId;
  final String? categoryId;
  final String? productId;
  final ReconciliationCountTarget countTarget;
  final String scopeLabel;
  final String baseUnit;
  final bool allowDecimals;
  final Quantity entries;
  final Quantity sales;
  final Quantity otherOut;
  final Quantity expectedWarehouse;
  final Quantity expectedSales;
  final Quantity manualCount;

  /// `manualCount - expectedForTarget` (negativo = faltante, positivo = sobrante, 0 = exacto).
  final Quantity difference;
  final String? note;
  final DateTime createdAt;

  bool get isProductCut => productId != null;
  bool get isCategoryCut => productId == null;

  Quantity get expectedTotal => expectedWarehouse + expectedSales;

  Quantity get expectedForTarget => switch (countTarget) {
    ReconciliationCountTarget.total => expectedTotal,
    ReconciliationCountTarget.warehouse => expectedWarehouse,
    ReconciliationCountTarget.sales => expectedSales,
  };

  bool get isBalanced => difference.isZero;

  @override
  List<Object?> get props => [
    id,
    servicePointId,
    categoryId,
    productId,
    countTarget,
    scopeLabel,
    baseUnit,
    allowDecimals,
    entries,
    sales,
    otherOut,
    expectedWarehouse,
    expectedSales,
    manualCount,
    difference,
    note,
    createdAt,
  ];
}

/// Parámetros de dominio para guardar un corte de auditoría en el historial.
final class CreateReconciliationSnapshotParams extends Equatable {
  const CreateReconciliationSnapshotParams({
    required this.servicePointId,
    this.categoryId,
    this.productId,
    this.countTarget = ReconciliationCountTarget.total,
    required this.scopeLabel,
    required this.baseUnit,
    required this.allowDecimals,
    required this.entries,
    required this.sales,
    required this.otherOut,
    required this.expectedWarehouse,
    required this.expectedSales,
    required this.manualCount,
    this.note,
    required this.createdAt,
  });

  final String servicePointId;
  final String? categoryId;
  final String? productId;
  final ReconciliationCountTarget countTarget;
  final String scopeLabel;
  final String baseUnit;
  final bool allowDecimals;
  final Quantity entries;
  final Quantity sales;
  final Quantity otherOut;
  final Quantity expectedWarehouse;
  final Quantity expectedSales;
  final Quantity manualCount;
  final String? note;
  final DateTime createdAt;

  Quantity get expectedTotal => expectedWarehouse + expectedSales;

  Quantity get expectedForTarget => switch (countTarget) {
    ReconciliationCountTarget.total => expectedTotal,
    ReconciliationCountTarget.warehouse => expectedWarehouse,
    ReconciliationCountTarget.sales => expectedSales,
  };

  Quantity get difference => manualCount - expectedForTarget;

  @override
  List<Object?> get props => [
    servicePointId,
    categoryId,
    productId,
    countTarget,
    scopeLabel,
    baseUnit,
    allowDecimals,
    entries,
    sales,
    otherOut,
    expectedWarehouse,
    expectedSales,
    manualCount,
    note,
    createdAt,
  ];
}
