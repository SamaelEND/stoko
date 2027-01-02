import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/product.dart';
import '../../../catalogs/domain/entities/product_variant.dart';

/// Línea de una venta en curso con precio de catálogo, variante opcional y
/// stock disponible en Venta + respaldo en Bodega.
final class SaleCartLine extends Equatable {
  SaleCartLine({
    required this.product,
    this.variant,
    this.selectedDetail,
    required this.categoryName,
    required this.quantity,
    required this.unitPrice,
    required this.availableStock,
    Quantity? warehouseStock,
  }) : warehouseStock = warehouseStock ?? Quantity.zero;

  final Product product;
  final ProductVariant? variant;
  final String? selectedDetail;
  final String categoryName;
  final Quantity quantity;
  final Money unitPrice;
  final Quantity availableStock;
  final Quantity warehouseStock;

  /// Clave única por combinación de producto + variante + detalle opcional.
  String get lineKey =>
      '${product.id}:${variant?.id ?? 0}:${selectedDetail ?? ''}';

  /// Etiqueta combinada de variante y detalle opcional (ej. `Abierta · Negro · M`).
  String? get variantDisplayLabel {
    final parts = [
      if (variant != null && variant!.label.trim().isNotEmpty)
        variant!.label.trim(),
      if (selectedDetail != null && selectedDetail!.trim().isNotEmpty)
        selectedDetail!.trim(),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Money get subtotal => Money(unitPrice.value * quantity.value);

  Quantity get totalAvailableStock => availableStock + warehouseStock;

  bool get usesWarehouseStock =>
      availableStock.compareTo(quantity) < 0 &&
      totalAvailableStock.compareTo(quantity) >= 0;

  Quantity get warehouseShortfall =>
      usesWarehouseStock ? (quantity - availableStock) : Quantity.zero;

  bool get hasInsufficientStock => totalAvailableStock.compareTo(quantity) < 0;

  SaleCartLine copyWith({
    Quantity? quantity,
    Quantity? availableStock,
    Quantity? warehouseStock,
    String? categoryName,
  }) {
    return SaleCartLine(
      product: product,
      variant: variant,
      selectedDetail: selectedDetail,
      categoryName: categoryName ?? this.categoryName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice,
      availableStock: availableStock ?? this.availableStock,
      warehouseStock: warehouseStock ?? this.warehouseStock,
    );
  }

  @override
  List<Object?> get props => [
    product,
    variant,
    selectedDetail,
    categoryName,
    quantity,
    unitPrice,
    availableStock,
    warehouseStock,
  ];
}
