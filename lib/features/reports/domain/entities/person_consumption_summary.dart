import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/person.dart';
import '../../../catalogs/domain/entities/product.dart';

/// Detalle de consumo interno de un producto por una persona.
final class PersonConsumptionItem extends Equatable {
  const PersonConsumptionItem({required this.product, required this.quantity});

  final Product product;
  final Quantity quantity;

  @override
  List<Object?> get props => [product, quantity];
}

/// Resumen agrupado de consumo interno por persona dentro de un punto de servicio.
final class PersonConsumptionSummary extends Equatable {
  const PersonConsumptionSummary({required this.person, required this.items});

  final Person person;
  final List<PersonConsumptionItem> items;

  @override
  List<Object?> get props => [person, items];
}
