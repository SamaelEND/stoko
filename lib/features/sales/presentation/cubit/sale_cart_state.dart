import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../domain/entities/sale_cart_line.dart';

/// Estado inmutable de la venta en curso (carrito ligado al punto activo).
final class SaleCartState extends Equatable {
  const SaleCartState({
    this.servicePointId,
    this.lines = const [],
    this.personId,
  });

  final String? servicePointId;
  final List<SaleCartLine> lines;
  final String? personId;

  bool get hasItems => lines.isNotEmpty;

  bool get isEmpty => lines.isEmpty;

  int get itemCount => lines.length;

  Money get total {
    var result = Money.zero;
    for (final line in lines) {
      result = result + line.subtotal;
    }
    return result;
  }

  bool get hasInsufficientStock =>
      lines.any((line) => line.hasInsufficientStock);

  bool get canCheckout => hasItems && !hasInsufficientStock;

  SaleCartLine? lineFor(String productId) {
    for (final line in lines) {
      if (line.product.id == productId) return line;
    }
    return null;
  }

  SaleCartLine? lineForKey(String lineKey) {
    for (final line in lines) {
      if (line.lineKey == lineKey) return line;
    }
    return null;
  }

  /// Suma las cantidades en el carrito para un producto (o una variante específica).
  Quantity? quantityInCartFor(String productId, {String? variantId}) {
    var total = Quantity.zero;
    var found = false;
    for (final line in lines) {
      if (line.product.id != productId) continue;
      if (variantId != null && line.variant?.id != variantId) continue;
      total = total + line.quantity;
      found = true;
    }
    return found ? total : null;
  }

  SaleCartState copyWith({
    String? servicePointId,
    List<SaleCartLine>? lines,
    String? personId,
    bool clearPersonId = false,
  }) {
    return SaleCartState(
      servicePointId: servicePointId ?? this.servicePointId,
      lines: lines ?? this.lines,
      personId: clearPersonId ? null : (personId ?? this.personId),
    );
  }

  @override
  List<Object?> get props => [servicePointId, lines, personId];
}
