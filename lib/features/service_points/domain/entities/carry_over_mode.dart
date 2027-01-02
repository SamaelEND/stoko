import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';
import '../../../inventory/domain/entities/product.dart';

/// Modalidades de inicio al crear un nuevo punto de servicio.
enum CarryOverMode {
  /// Todo el catálogo inicia con Bodega = 0 y Venta = 0.
  startEmpty,

  /// Suma Bodega + Venta del punto origen y lo carga íntegro en Bodega.
  allToWarehouse,

  /// Conserva los mismos saldos de Bodega y Venta del punto origen.
  keepDistribution,
}

/// Producto con sobrante positivo elegible para arrastre selectivo hacia un nuevo punto.
final class CarryOverCandidate extends Equatable {
  const CarryOverCandidate({
    required this.product,
    required this.warehouseStock,
    required this.salesStock,
  });

  final Product product;
  final Quantity warehouseStock;
  final Quantity salesStock;

  Quantity get totalStock => warehouseStock + salesStock;

  @override
  List<Object?> get props => [product, warehouseStock, salesStock];
}
