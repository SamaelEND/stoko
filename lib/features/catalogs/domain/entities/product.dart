import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import 'product_package.dart';

/// Producto reutilizable del catálogo global en unidad base con presentaciones asignadas.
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
    this.isActive = true,
  });

  final int id;
  final int categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final Money? salePrice;
  final List<ProductPackage> packages;
  final bool isActive;

  List<ProductPackage> get effectivePackages => packages;

  bool get hasPackage => packages.isNotEmpty;

  ProductPackage? get primaryPackage =>
      packages.isEmpty ? null : packages.first;

  Product copyWith({
    int? id,
    int? categoryId,
    String? sku,
    String? name,
    String? baseUnit,
    bool? allowDecimals,
    Money? salePrice,
    bool clearSalePrice = false,
    List<ProductPackage>? packages,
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
    isActive,
  ];
}
