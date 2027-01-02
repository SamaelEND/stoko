import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../inventory/domain/entities/product.dart';

/// Fila del Cuadrante de Cuadre por producto con aritmética decimal exacta.
final class ReconciliationRow extends Equatable {
  const ReconciliationRow({
    required this.product,
    required this.categoryName,
    required this.initialStock,
    required this.purchases,
    required this.netAdjustments,
    required this.sales,
    required this.internalUse,
    required this.waste,
    required this.actualWarehouse,
    required this.actualSales,
    required this.purchaseCost,
  });

  final Product product;
  final String categoryName;
  final Quantity initialStock;
  final Quantity purchases;

  /// Suma algebraica de ajustes positivos y negativos.
  final Quantity netAdjustments;
  final Quantity sales;
  final Quantity internalUse;
  final Quantity waste;
  final Quantity actualWarehouse;
  final Quantity actualSales;
  final Money purchaseCost;

  /// Inicial + Compras ± Ajustes - Ventas - Uso Interno - Mermas.
  Quantity get expectedFinal =>
      initialStock + purchases + netAdjustments - sales - internalUse - waste;

  /// Saldo actual en el punto (Bodega + Venta).
  Quantity get actualFinal => actualWarehouse + actualSales;

  bool get isBalanced => expectedFinal == actualFinal;

  @override
  List<Object?> get props => [
    product,
    categoryName,
    initialStock,
    purchases,
    netAdjustments,
    sales,
    internalUse,
    waste,
    actualWarehouse,
    actualSales,
    purchaseCost,
  ];
}

/// Reporte completo del Cuadrante de Cuadre para un punto de servicio.
final class ReconciliationReport extends Equatable {
  const ReconciliationReport({
    required this.servicePointId,
    required this.servicePointName,
    required this.rows,
  });

  final String servicePointId;
  final String servicePointName;
  final List<ReconciliationRow> rows;

  Money get totalPurchaseCost {
    var total = Money.zero;
    for (final row in rows) {
      total = total + row.purchaseCost;
    }
    return total;
  }

  bool get allBalanced => rows.every((row) => row.isBalanced);

  @override
  List<Object?> get props => [servicePointId, servicePointName, rows];
}
