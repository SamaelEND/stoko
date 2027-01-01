import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/value_objects/quantity.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/sale_cart_line.dart';
import 'sale_cart_state.dart';

/// Carrito en memoria del punto de servicio activo. Toda la aritmética de
/// cantidades, subtotales y validación de stock vive aquí, nunca en widgets.
class SaleCartCubit extends Cubit<SaleCartState> {
  SaleCartCubit() : super(const SaleCartState());

  /// Asocia el carrito al punto activo; cambiar de punto descarta la venta en curso.
  void bindServicePoint(int? servicePointId) {
    if (state.servicePointId == servicePointId) return;
    emit(SaleCartState(servicePointId: servicePointId));
  }

  String? addItem(InventoryItem item, Quantity quantity) {
    final unitPrice = item.product.salePrice;
    if (unitPrice == null) {
      return '${item.product.name} no tiene precio de venta configurado.';
    }

    final existingIndex = state.lines.indexWhere(
      (line) => line.product.id == item.product.id,
    );
    if (existingIndex >= 0) {
      final existing = state.lines[existingIndex];
      final nextQuantity = existing.quantity + quantity;
      final error = _validateQuantity(
        product: item,
        quantity: nextQuantity,
        available: item.salesStock,
      );
      if (error != null) return error;

      final nextLines = [...state.lines];
      nextLines[existingIndex] = existing.copyWith(
        quantity: nextQuantity,
        availableStock: item.salesStock,
      );
      emit(state.copyWith(lines: List.unmodifiable(nextLines)));
      return null;
    }

    final error = _validateQuantity(
      product: item,
      quantity: quantity,
      available: item.salesStock,
    );
    if (error != null) return error;

    final line = SaleCartLine(
      product: item.product,
      categoryName: item.categoryName,
      quantity: quantity,
      unitPrice: unitPrice,
      availableStock: item.salesStock,
    );
    emit(state.copyWith(lines: List.unmodifiable([...state.lines, line])));
    return null;
  }

  /// Agrega una cantidad capturada como texto desde la tarjeta del producto.
  String? addItemText(InventoryItem item, String rawQuantity) {
    late final Quantity quantity;
    try {
      quantity = Quantity.parse(rawQuantity);
    } on FormatException catch (error) {
      return error.message;
    }
    return addItem(item, quantity);
  }

  String? updateQuantity(int productId, Quantity quantity) {
    final index = state.lines.indexWhere(
      (line) => line.product.id == productId,
    );
    if (index < 0) return null;
    final line = state.lines[index];
    if (!quantity.isPositive) {
      return 'La cantidad debe ser mayor a cero.';
    }
    if (!line.product.allowDecimals && !quantity.value.isInteger) {
      return '${line.product.name} no permite decimales.';
    }
    if (line.availableStock.compareTo(quantity) < 0) {
      return _stockMessage(
        name: line.product.name,
        available: line.availableStock,
        allowDecimals: line.product.allowDecimals,
        baseUnit: line.product.baseUnit,
      );
    }
    final nextLines = [...state.lines];
    nextLines[index] = line.copyWith(quantity: quantity);
    emit(state.copyWith(lines: List.unmodifiable(nextLines)));
    return null;
  }

  String? increment(int productId) {
    final line = state.lineFor(productId);
    if (line == null) return null;
    return updateQuantity(productId, line.quantity + Quantity.fromInt(1));
  }

  String? decrement(int productId) {
    final line = state.lineFor(productId);
    if (line == null) return null;
    final next = line.quantity - Quantity.fromInt(1);
    if (!next.isPositive) return null;
    return updateQuantity(productId, next);
  }

  void removeItem(int productId) {
    final nextLines = state.lines
        .where((line) => line.product.id != productId)
        .toList(growable: false);
    if (nextLines.length == state.lines.length) return;
    emit(state.copyWith(lines: List.unmodifiable(nextLines)));
  }

  void selectPerson(int? personId) {
    if (personId == null) {
      if (state.personId == null) return;
      emit(state.copyWith(clearPersonId: true));
      return;
    }
    if (state.personId == personId) return;
    emit(state.copyWith(personId: personId));
  }

  /// Actualiza el stock disponible de cada línea tras recargar el inventario.
  void syncInventory(List<InventoryItem> items, {required int servicePointId}) {
    if (state.servicePointId != servicePointId || state.lines.isEmpty) return;
    final byProductId = {for (final item in items) item.product.id: item};
    var changed = false;
    final nextLines = state.lines
        .map((line) {
          final item = byProductId[line.product.id];
          final available = item?.salesStock ?? Quantity.zero;
          if (available == line.availableStock) return line;
          changed = true;
          return line.copyWith(availableStock: available);
        })
        .toList(growable: false);
    if (changed) {
      emit(state.copyWith(lines: List.unmodifiable(nextLines)));
    }
  }

  /// Vacía la venta en curso conservando el punto ligado.
  void clear() {
    emit(SaleCartState(servicePointId: state.servicePointId));
  }

  String? _validateQuantity({
    required InventoryItem product,
    required Quantity quantity,
    required Quantity available,
  }) {
    if (!quantity.isPositive) {
      return 'La cantidad debe ser mayor a cero.';
    }
    if (!product.product.allowDecimals && !quantity.value.isInteger) {
      return '${product.product.name} no permite decimales.';
    }
    if (available.compareTo(quantity) < 0) {
      return _stockMessage(
        name: product.product.name,
        available: available,
        allowDecimals: product.product.allowDecimals,
        baseUnit: product.product.baseUnit,
      );
    }
    return null;
  }

  String _stockMessage({
    required String name,
    required Quantity available,
    required bool allowDecimals,
    required String baseUnit,
  }) {
    final availableText = available.format(allowDecimals: allowDecimals);
    return 'Stock insuficiente en Venta para $name '
        '(disponible: $availableText $baseUnit).';
  }
}
