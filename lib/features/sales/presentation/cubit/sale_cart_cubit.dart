import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/value_objects/quantity.dart';
import '../../../inventory/domain/entities/product_variant.dart';
import '../../../inventory/domain/entities/inventory_item.dart';
import '../../domain/entities/sale_cart_line.dart';
import 'sale_cart_state.dart';

/// Carrito en memoria del punto de servicio activo. Toda la aritmética de
/// cantidades, subtotales y validación de stock vive aquí, nunca en widgets.
class SaleCartCubit extends Cubit<SaleCartState> {
  SaleCartCubit() : super(const SaleCartState());

  /// Asocia el carrito al punto activo; cambiar de punto descarta la venta en curso.
  void bindServicePoint(String? servicePointId) {
    if (state.servicePointId == servicePointId) return;
    emit(SaleCartState(servicePointId: servicePointId));
  }

  String? addItem(
    InventoryItem item,
    Quantity quantity, {
    ProductVariant? variant,
    String? selectedDetail,
  }) {
    final unitPrice = item.product.effectiveSalePrice(variant);
    if (unitPrice == null) {
      return '${item.product.name} no tiene precio de venta configurado.';
    }

    final normalizedDetail = selectedDetail?.trim();
    final effectiveDetail =
        (normalizedDetail == null || normalizedDetail.isEmpty)
        ? null
        : normalizedDetail;
    final availableSales = item.salesStockFor(variant);
    final availableWarehouse = item.warehouseStockFor(variant);
    final generalFallback =
        (variant != null && item.product.trackStockByVariant)
        ? item.effectiveBaseTotalStock
        : Quantity.zero;
    final targetKey =
        '${item.product.id}:${variant?.id ?? 0}:${effectiveDetail ?? ''}';

    final existingIndex = state.lines.indexWhere(
      (line) => line.lineKey == targetKey,
    );

    final otherInSameBucket = _otherQuantityInStockBucket(
      productId: item.product.id,
      trackByVariant: item.product.trackStockByVariant,
      variantId: variant?.id,
      excludingLineKey: targetKey,
    );
    final otherGeneralUsed = _otherGeneralFallbackUsed(
      productId: item.product.id,
      excludingLineKey: targetKey,
    );

    if (existingIndex >= 0) {
      final existing = state.lines[existingIndex];
      final nextQuantity = existing.quantity + quantity;
      final error = _validateQuantity(
        item: item,
        quantity: nextQuantity,
        totalRequestedInBucket: nextQuantity + otherInSameBucket,
        availableSales: availableSales,
        availableWarehouse: availableWarehouse,
        generalFallback: generalFallback,
        otherGeneralUsed: otherGeneralUsed,
      );
      if (error != null) return error;

      final nextLines = [...state.lines];
      nextLines[existingIndex] = existing.copyWith(
        quantity: nextQuantity,
        availableStock: availableSales,
        warehouseStock: availableWarehouse,
        generalFallbackStock: generalFallback,
      );
      emit(state.copyWith(lines: List.unmodifiable(nextLines)));
      return null;
    }

    final error = _validateQuantity(
      item: item,
      quantity: quantity,
      totalRequestedInBucket: quantity + otherInSameBucket,
      availableSales: availableSales,
      availableWarehouse: availableWarehouse,
      generalFallback: generalFallback,
      otherGeneralUsed: otherGeneralUsed,
    );
    if (error != null) return error;

    final line = SaleCartLine(
      product: item.product,
      variant: variant,
      selectedDetail: effectiveDetail,
      categoryName: item.categoryName,
      quantity: quantity,
      unitPrice: unitPrice,
      availableStock: availableSales,
      warehouseStock: availableWarehouse,
      generalFallbackStock: generalFallback,
    );
    emit(state.copyWith(lines: List.unmodifiable([...state.lines, line])));
    return null;
  }

  /// Agrega una cantidad capturada como texto desde la tarjeta o diálogo.
  String? addItemText(
    InventoryItem item,
    String rawQuantity, {
    ProductVariant? variant,
    String? selectedDetail,
  }) {
    late final Quantity quantity;
    try {
      quantity = Quantity.parse(rawQuantity);
    } on FormatException catch (error) {
      return error.message;
    }
    return addItem(
      item,
      quantity,
      variant: variant,
      selectedDetail: selectedDetail,
    );
  }

  String? updateQuantityByKey(String lineKey, Quantity quantity) {
    final index = state.lines.indexWhere((line) => line.lineKey == lineKey);
    if (index < 0) return null;
    final line = state.lines[index];
    if (!quantity.isPositive) {
      return 'La cantidad debe ser mayor a cero.';
    }
    if (!line.product.allowDecimals && !quantity.value.isInteger) {
      return '${line.product.name} no permite decimales.';
    }
    final otherInBucket = _otherQuantityInStockBucket(
      productId: line.product.id,
      trackByVariant: line.product.trackStockByVariant,
      variantId: line.variant?.id,
      excludingLineKey: lineKey,
    );
    final totalRequested = quantity + otherInBucket;
    final otherGeneralUsed = _otherGeneralFallbackUsed(
      productId: line.product.id,
      excludingLineKey: lineKey,
    );
    final remainingGeneral = line.generalFallbackStock - otherGeneralUsed;
    final effectiveCap =
        line.ownAvailableStock +
        (remainingGeneral.isPositive ? remainingGeneral : Quantity.zero);
    if (effectiveCap.compareTo(totalRequested) < 0) {
      return _stockMessage(
        name: line.product.name,
        availableSales: line.availableStock,
        availableWarehouse: line.warehouseStock,
        generalFallback: remainingGeneral.isPositive
            ? remainingGeneral
            : Quantity.zero,
        allowDecimals: line.product.allowDecimals,
        baseUnit: line.product.baseUnit,
      );
    }
    final nextLines = [...state.lines];
    nextLines[index] = line.copyWith(quantity: quantity);
    emit(state.copyWith(lines: List.unmodifiable(nextLines)));
    return null;
  }

  String? updateQuantity(String productId, Quantity quantity) {
    final line = state.lineFor(productId);
    if (line == null) return null;
    return updateQuantityByKey(line.lineKey, quantity);
  }

  String? incrementKey(String lineKey) {
    final line = state.lineForKey(lineKey);
    if (line == null) return null;
    return updateQuantityByKey(lineKey, line.quantity + Quantity.fromInt(1));
  }

  String? decrementKey(String lineKey) {
    final line = state.lineForKey(lineKey);
    if (line == null) return null;
    final next = line.quantity - Quantity.fromInt(1);
    if (!next.isPositive) return null;
    return updateQuantityByKey(lineKey, next);
  }

  void removeLineKey(String lineKey) {
    final nextLines = state.lines
        .where((line) => line.lineKey != lineKey)
        .toList(growable: false);
    if (nextLines.length == state.lines.length) return;
    emit(state.copyWith(lines: List.unmodifiable(nextLines)));
  }

  String? increment(String productId) {
    final line = state.lineFor(productId);
    if (line == null) return null;
    return incrementKey(line.lineKey);
  }

  String? decrement(String productId) {
    final line = state.lineFor(productId);
    if (line == null) return null;
    return decrementKey(line.lineKey);
  }

  void removeItem(String productId) {
    final line = state.lineFor(productId);
    if (line == null) return;
    removeLineKey(line.lineKey);
  }

  void selectPerson(String? personId) {
    if (personId == null) {
      if (state.personId == null) return;
      emit(state.copyWith(clearPersonId: true));
      return;
    }
    if (state.personId == personId) return;
    emit(state.copyWith(personId: personId));
  }

  /// Actualiza el stock disponible de cada línea tras recargar el inventario.
  void syncInventory(
    List<InventoryItem> items, {
    required String servicePointId,
  }) {
    if (state.servicePointId != servicePointId || state.lines.isEmpty) return;
    final byProductId = {for (final item in items) item.product.id: item};
    var changed = false;
    final nextLines = state.lines
        .map((line) {
          final item = byProductId[line.product.id];
          final availableSales =
              item?.salesStockFor(line.variant) ?? Quantity.zero;
          final availableWarehouse =
              item?.warehouseStockFor(line.variant) ?? Quantity.zero;
          final generalFallback =
              (item != null &&
                  line.variant != null &&
                  item.product.trackStockByVariant)
              ? item.effectiveBaseTotalStock
              : Quantity.zero;
          if (availableSales == line.availableStock &&
              availableWarehouse == line.warehouseStock &&
              generalFallback == line.generalFallbackStock) {
            return line;
          }
          changed = true;
          return line.copyWith(
            availableStock: availableSales,
            warehouseStock: availableWarehouse,
            generalFallbackStock: generalFallback,
          );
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

  Quantity _otherQuantityInStockBucket({
    required String productId,
    required bool trackByVariant,
    required String? variantId,
    required String excludingLineKey,
  }) {
    var total = Quantity.zero;
    for (final line in state.lines) {
      if (line.lineKey == excludingLineKey) continue;
      if (line.product.id != productId) continue;
      if (trackByVariant && line.variant?.id != variantId) continue;
      total = total + line.quantity;
    }
    return total;
  }

  Quantity _otherGeneralFallbackUsed({
    required String productId,
    required String excludingLineKey,
  }) {
    var used = Quantity.zero;
    for (final line in state.lines) {
      if (line.lineKey == excludingLineKey) continue;
      if (line.product.id != productId) continue;
      if (line.usesGeneralStock) {
        used = used + line.generalShortfall;
      }
    }
    return used;
  }

  /// Devuelve cuánto del stock General del producto ya fue comprometido por
  /// otras líneas del carrito (para mostrar el disponible real en el modal).
  Quantity generalFallbackUsedForProduct(String productId) {
    return _otherGeneralFallbackUsed(
      productId: productId,
      excludingLineKey: '',
    );
  }

  String? _validateQuantity({
    required InventoryItem item,
    required Quantity quantity,
    required Quantity totalRequestedInBucket,
    required Quantity availableSales,
    required Quantity availableWarehouse,
    required Quantity generalFallback,
    required Quantity otherGeneralUsed,
  }) {
    if (!quantity.isPositive) {
      return 'La cantidad debe ser mayor a cero.';
    }
    if (!item.product.allowDecimals && !quantity.value.isInteger) {
      return '${item.product.name} no permite decimales.';
    }
    final remainingGeneral = generalFallback - otherGeneralUsed;
    final usableGeneral = remainingGeneral.isPositive
        ? remainingGeneral
        : Quantity.zero;
    final totalAvailable = availableSales + availableWarehouse + usableGeneral;
    if (totalAvailable.compareTo(totalRequestedInBucket) < 0) {
      return _stockMessage(
        name: item.product.name,
        availableSales: availableSales,
        availableWarehouse: availableWarehouse,
        generalFallback: usableGeneral,
        allowDecimals: item.product.allowDecimals,
        baseUnit: item.product.baseUnit,
      );
    }
    return null;
  }

  String _stockMessage({
    required String name,
    required Quantity availableSales,
    required Quantity availableWarehouse,
    Quantity? generalFallback,
    required bool allowDecimals,
    required String baseUnit,
  }) {
    final salesText = availableSales.format(allowDecimals: allowDecimals);
    final hasExtra =
        availableWarehouse.isPositive ||
        (generalFallback != null && generalFallback.isPositive);
    if (hasExtra) {
      final parts = <String>['Venta: $salesText'];
      if (availableWarehouse.isPositive) {
        parts.add(
          'Bodega: ${availableWarehouse.format(allowDecimals: allowDecimals)}',
        );
      }
      if (generalFallback != null && generalFallback.isPositive) {
        parts.add(
          'General: ${generalFallback.format(allowDecimals: allowDecimals)}',
        );
      }
      return 'Existencias insuficientes para $name (${parts.join(', ')} $baseUnit).';
    }
    return 'Solo hay $salesText $baseUnit disponibles en Venta para $name.';
  }
}
