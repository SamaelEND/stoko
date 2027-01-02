import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import 'product_package.dart';
import 'product_variant.dart';

/// Producto reutilizable del catálogo global en unidad base con presentaciones y variantes asignadas.
final class Product extends Equatable {
  const Product({
    required this.id,
    required this.categoryId,
    this.sku = '',
    required this.name,
    required this.baseUnit,
    this.allowDecimals = false,
    this.salePrice,
    this.packages = const [],
    this.variants = const [],
    this.optionalAttributeIds = const [],
    this.trackStockByVariant = false,
    this.isActive = true,
  });

  final String id;
  final String categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final Money? salePrice;
  final List<ProductPackage> packages;
  final List<ProductVariant> variants;
  final List<String> optionalAttributeIds;
  final bool trackStockByVariant;
  final bool isActive;

  List<ProductPackage> get effectivePackages => packages;

  bool get hasPackage => packages.isNotEmpty;

  ProductPackage? get primaryPackage =>
      packages.isEmpty ? null : packages.first;

  List<ProductVariant> get activeVariants =>
      variants.where((v) => v.isActive).toList(growable: false);

  bool get hasVariants => variants.isNotEmpty;

  bool get hasActiveVariants => activeVariants.isNotEmpty;

  /// Resuelve el precio efectivo de venta (prioriza el precio de la variante si tiene).
  Money? effectiveSalePrice([ProductVariant? variant]) =>
      variant?.salePrice ?? salePrice;

  Product copyWith({
    String? id,
    String? categoryId,
    String? sku,
    String? name,
    String? baseUnit,
    bool? allowDecimals,
    Money? salePrice,
    bool clearSalePrice = false,
    List<ProductPackage>? packages,
    List<ProductVariant>? variants,
    List<String>? optionalAttributeIds,
    bool? trackStockByVariant,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      baseUnit: baseUnit ?? this.baseUnit,
      allowDecimals: allowDecimals ?? this.allowDecimals,
      salePrice: clearSalePrice ? null : (salePrice ?? this.salePrice),
      packages: packages ?? this.packages,
      variants: variants ?? this.variants,
      optionalAttributeIds: optionalAttributeIds ?? this.optionalAttributeIds,
      trackStockByVariant: trackStockByVariant ?? this.trackStockByVariant,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
    salePrice,
    packages,
    variants,
    optionalAttributeIds,
    trackStockByVariant,
    isActive,
  ];
}
