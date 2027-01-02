import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';

/// Presentación asignada a un producto con su equivalencia exacta en unidad base.
final class ProductPackage extends Equatable {
  const ProductPackage({
    this.id = '',
    this.productId = '',
    required this.packageId,
    required this.name,
    required this.quantityPerPackage,
  });

  final String id;
  final String productId;
  final String packageId;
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
