import 'package:equatable/equatable.dart';

import '../../../catalogs/domain/entities/person.dart';
import '../../../catalogs/domain/entities/product.dart';
import '../../../inventory/domain/entities/movement.dart';

/// Entrada enriquecida de bitácora uniendo movimiento, producto, categoría y persona.
final class MovementLogEntry extends Equatable {
  const MovementLogEntry({
    required this.movement,
    required this.product,
    required this.categoryName,
    this.person,
  });

  final Movement movement;
  final Product product;
  final String categoryName;
  final Person? person;

  /// Nombre del producto acompañado de su variante cuando el movimiento la incluye.
  String get productDisplayName {
    final label = movement.variantLabel?.trim();
    if (label == null || label.isEmpty) return product.name;
    return '${product.name} ($label)';
  }

  @override
  List<Object?> get props => [movement, product, categoryName, person];
}
