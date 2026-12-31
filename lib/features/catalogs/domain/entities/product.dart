import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import 'product_package.dart';

/// Producto reutilizable del catálogo global en unidad base con soporte de múltiples empaques.
final class Product extends Equatable {
  const Product({
    required this.id,
    required this.categoryId,
    this.sku = '',
    required this.name,
    required this.baseUnit,
    this.allowDecimals = false,
    this.packageName,
    this.quantityPerPackage,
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
  final String? packageName;
  final Quantity? quantityPerPackage;
  final Money? salePrice;
  final List<ProductPackage> packages;
  final bool isActive;

  /// Lista efectiva de presentaciones (usa `packages` o, si está vacía, el empaque legacy).
  List<ProductPackage> get effectivePackages {
    if (packages.isNotEmpty) return packages;
    if (packageName != null &&
        packageName!.trim().isNotEmpty &&
        quantityPerPackage != null &&
        quantityPerPackage!.isPositive) {
      return [
        ProductPackage(
          productId: id,
          name: packageName!.trim(),
          quantityPerPackage: quantityPerPackage!,
        ),
      ];
    }
    return const [];
  }

  bool get hasPackage => effectivePackages.isNotEmpty;

  ProductPackage? get primaryPackage =>
      effectivePackages.isEmpty ? null : effectivePackages.first;

  Product copyWith({
    int? id,
    int? categoryId,
    String? sku,
    String? name,
    String? baseUnit,
    bool? allowDecimals,
    String? packageName,
    bool clearPackageName = false,
    Quantity? quantityPerPackage,
    bool clearQuantityPerPackage = false,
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
      packageName: clearPackageName ? null : (packageName ?? this.packageName),
      quantityPerPackage: clearQuantityPerPackage
          ? null
          : (quantityPerPackage ?? this.quantityPerPackage),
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
    packageName,
    quantityPerPackage,
    salePrice,
    packages,
    isActive,
  ];
}
