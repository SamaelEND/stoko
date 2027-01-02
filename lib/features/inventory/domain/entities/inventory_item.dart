import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/product.dart';
import '../../../catalogs/domain/entities/product_variant.dart';

/// Saldo en Bodega y Venta de una variante específica dentro de un punto.
final class VariantStockBalance extends Equatable {
  const VariantStockBalance({
    required this.warehouseStock,
    required this.salesStock,
  });

  final Quantity warehouseStock;
  final Quantity salesStock;

  Quantity get totalStock => warehouseStock + salesStock;

  @override
  List<Object?> get props => [warehouseStock, salesStock];
}

/// Vista de dominio de un producto con sus saldos actuales de Bodega y Venta.
final class InventoryItem extends Equatable {
  const InventoryItem({
    required this.product,
    required this.categoryName,
    required this.warehouseStock,
    required this.salesStock,
    this.hasPointStock = false,
    this.variantStocks = const {},
    this.baseWarehouseStock,
    this.baseSalesStock,
  });

  final Product product;
  final String categoryName;
  final Quantity warehouseStock;
  final Quantity salesStock;

  /// Indica si el producto ya tiene registro de stock (al menos una compra o
  /// movimiento) en el punto de servicio consultado.
  final bool hasPointStock;

  /// Saldos por variante (`variantId -> saldo`) cuando el producto maneja existencias por variante.
  final Map<int, VariantStockBalance> variantStocks;

  /// Saldo general (`variantId == null`) en Bodega antes de repartirse a variantes.
  final Quantity? baseWarehouseStock;

  /// Saldo general (`variantId == null`) en Venta antes de repartirse a variantes.
  final Quantity? baseSalesStock;

  Quantity get effectiveBaseWarehouseStock =>
      baseWarehouseStock ??
      (variantStocks.isEmpty ? warehouseStock : Quantity.zero);

  Quantity get effectiveBaseSalesStock =>
      baseSalesStock ?? (variantStocks.isEmpty ? salesStock : Quantity.zero);

  Quantity get effectiveBaseTotalStock =>
      effectiveBaseWarehouseStock + effectiveBaseSalesStock;

  bool get hasVariantStock =>
      variantStocks.values.any((b) => b.totalStock.isPositive);

  Quantity get totalStock => warehouseStock + salesStock;

  /// Saldo propio en Bodega de una variante específica (sin mezclar con General ni totales).
  Quantity variantWarehouseStock(int variantId) =>
      variantStocks[variantId]?.warehouseStock ?? Quantity.zero;

  /// Saldo propio en Venta de una variante específica (sin mezclar con General ni totales).
  Quantity variantSalesStock(int variantId) =>
      variantStocks[variantId]?.salesStock ?? Quantity.zero;

  /// Devuelve el saldo en Venta operable en Ventas: si `trackStockByVariant` está
  /// activo usa el saldo de [variant]; si está desactivado usa solo `Venta general`
  /// para no ofrecer piezas que están guardadas en variantes.
  Quantity salesStockFor([ProductVariant? variant]) {
    if (variant != null && product.trackStockByVariant) {
      return variantSalesStock(variant.id);
    }
    return effectiveBaseSalesStock;
  }

  /// Devuelve el saldo en Bodega operable en Ventas (propio de variante o `Bodega general`).
  Quantity warehouseStockFor([ProductVariant? variant]) {
    if (variant != null && product.trackStockByVariant) {
      return variantWarehouseStock(variant.id);
    }
    return effectiveBaseWarehouseStock;
  }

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
    variantStocks,
    baseWarehouseStock,
    baseSalesStock,
  ];
}
