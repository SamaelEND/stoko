import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';

/// Presentación asignada a un producto con su equivalencia exacta en unidad base.
final class ProductPackage extends Equatable {
  const ProductPackage({
    this.id = 0,
    this.productId = 0,
    required this.packageId,
    required this.name,
    required this.quantityPerPackage,
  });

  final int id;
  final int productId;
  final int packageId;
  final String name;
  final Quantity quantityPerPackage;

  /// Etiqueta legible para selectores y tarjetas (ej. `Caja · 24 pza`).
  String formatLabel({required String baseUnit, required bool allowDecimals}) {
    final qty = quantityPerPackage.format(allowDecimals: allowDecimals);
    return '$name ($qty $baseUnit)';
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    packageId,
    name,
    quantityPerPackage,
  ];
}
