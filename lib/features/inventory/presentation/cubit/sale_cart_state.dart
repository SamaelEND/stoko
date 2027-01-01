import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';
import '../../domain/entities/sale_cart_line.dart';

/// Estado inmutable de la venta en curso (carrito ligado al punto activo).
final class SaleCartState extends Equatable {
  const SaleCartState({
    this.servicePointId,
    this.lines = const [],
    this.personId,
  });

  final int? servicePointId;
  final List<SaleCartLine> lines;
  final int? personId;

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

  SaleCartLine? lineFor(int productId) {
    for (final line in lines) {
      if (line.product.id == productId) return line;
    }
    return null;
  }

  SaleCartState copyWith({
    int? servicePointId,
    List<SaleCartLine>? lines,
    int? personId,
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
