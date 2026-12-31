import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/product.dart';

/// Vista de dominio de un producto con sus saldos actuales de Bodega y Venta.
final class InventoryItem extends Equatable {
  const InventoryItem({
    required this.product,
    required this.categoryName,
    required this.warehouseStock,
    required this.salesStock,
    this.hasPointStock = false,
  });

  final Product product;
  final String categoryName;
  final Quantity warehouseStock;
  final Quantity salesStock;

  /// Indica si el producto ya tiene registro de stock (al menos una compra o
  /// movimiento) en el punto de servicio consultado.
  final bool hasPointStock;

  Quantity get totalStock => warehouseStock + salesStock;

  /// Expresa [quantity] en su equivalente de empaques con aritmética decimal exacta.
  /// Devuelve `null` si el producto no maneja empaque o la cantidad es cero.
  String? formatPackageEquivalent(Quantity quantity) {
    final primary = product.primaryPackage;
    if (primary == null || !quantity.isPositive) return null;
    final perPackage = primary.quantityPerPackage.value;
    if (perPackage <= Decimal.zero) return null;

    // División entera exacta sobre escala de milésimas para evitar punto flotante.
    final qtyScaled = quantity.value.shift(Quantity.scale).toBigInt();
    final pkgScaled = perPackage.shift(Quantity.scale).toBigInt();
    if (pkgScaled <= BigInt.zero) return null;

    final wholePackages = qtyScaled ~/ pkgScaled;
    final remainderScaled = qtyScaled % pkgScaled;
    if (wholePackages == BigInt.zero) return null;

    final pkgName = primary.name;
    if (remainderScaled == BigInt.zero) {
      return '$wholePackages $pkgName';
    }
    final remainder = Quantity(
      Decimal.fromBigInt(remainderScaled).shift(-Quantity.scale),
    );
    return '$wholePackages $pkgName + ${remainder.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}';
  }

  @override
  List<Object?> get props => [
    product,
    categoryName,
    warehouseStock,
    salesStock,
    hasPointStock,
  ];
}
