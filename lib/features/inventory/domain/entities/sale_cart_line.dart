import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/product.dart';

/// Línea de una venta en curso con precio de catálogo y stock disponible en Venta.
final class SaleCartLine extends Equatable {
  const SaleCartLine({
    required this.product,
    required this.categoryName,
    required this.quantity,
    required this.unitPrice,
    required this.availableStock,
  });

  final Product product;
  final String categoryName;
  final Quantity quantity;
  final Money unitPrice;
  final Quantity availableStock;

  Money get subtotal => Money(unitPrice.value * quantity.value);

  bool get hasInsufficientStock => availableStock.compareTo(quantity) < 0;

  SaleCartLine copyWith({
    Quantity? quantity,
    Quantity? availableStock,
    String? categoryName,
  }) {
    return SaleCartLine(
      product: product,
      categoryName: categoryName ?? this.categoryName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice,
      availableStock: availableStock ?? this.availableStock,
    );
  }

  @override
  List<Object?> get props => [
    product,
    categoryName,
    quantity,
    unitPrice,
    availableStock,
  ];
}
