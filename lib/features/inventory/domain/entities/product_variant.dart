import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import 'variant_attribute.dart';

/// Variante concreta asignada a un producto (ej. Abierta · Negro · M).
final class ProductVariant extends Equatable {
  const ProductVariant({
    required this.id,
    required this.productId,
    required this.sku,
    required this.label,
    this.salePrice,
    this.isActive = true,
    this.attributeValues = const [],
  });

  final String id;
  final String productId;
  final String sku;
  final String label;
  final Money? salePrice;
  final bool isActive;
  final List<VariantAttributeValue> attributeValues;

  ProductVariant copyWith({
    String? id,
    String? productId,
    String? sku,
    String? label,
    Money? salePrice,
    bool clearSalePrice = false,
    bool? isActive,
    List<VariantAttributeValue>? attributeValues,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      sku: sku ?? this.sku,
      label: label ?? this.label,
      salePrice: clearSalePrice ? null : (salePrice ?? this.salePrice),
      isActive: isActive ?? this.isActive,
      attributeValues: attributeValues ?? this.attributeValues,
    );
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    sku,
    label,
    salePrice,
    isActive,
    attributeValues,
  ];
}
