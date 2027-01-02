import '../../../../inventory/domain/utils/product_sku_generator.dart';
import '../../../../inventory/domain/entities/inventory_item.dart';
import 'sales_product_card.dart';

/// Productos ofertables en el punto de venta: activos y con stock operable en Venta
/// (por variante si `trackStockByVariant` está activo, o en Venta general si está desactivado).
List<InventoryItem> sellableItemsFor(List<InventoryItem> items) {
  return items
      .where((item) {
        if (!item.product.isActive) return false;
        if (item.product.trackStockByVariant) {
          return item.salesStock.isPositive;
        }
        return item.effectiveBaseSalesStock.isPositive;
      })
      .toList(growable: false);
}

/// Proyecta los productos filtrados a una única tarjeta por producto en Ventas
/// (las variantes se seleccionan dentro del modal al agregar al carrito).
List<SellableEntry> expandSellableEntries(
  List<InventoryItem> items, {
  String query = '',
}) {
  return items.map((item) => SellableEntry(item: item)).toList(growable: false);
}

/// Conteo de productos vendibles por categoría para el panel de filtros.
Map<String, int> countSellableByCategory(List<InventoryItem> sellableItems) {
  final counts = <String, int>{};
  for (final item in sellableItems) {
    counts[item.product.categoryId] =
        (counts[item.product.categoryId] ?? 0) + 1;
  }
  return counts;
}

/// Aplica búsqueda por tokens (SKU, nombre, variante, categoría, unidad) y categorías.
List<InventoryItem> filterSellableItems(
  List<InventoryItem> sellableItems, {
  required String query,
  required Set<String> categoryIds,
}) {
  final normalized = query.trim().toLowerCase();
  return sellableItems
      .where((item) {
        if (categoryIds.isNotEmpty &&
            !categoryIds.contains(item.product.categoryId)) {
          return false;
        }
        if (normalized.isEmpty) return true;
        return ProductSkuGenerator.matchesSearchTokens(normalized, [
          item.product.sku,
          item.product.name,
          item.categoryName,
          item.product.baseUnit,
          for (final v in item.product.activeVariants) ...[v.sku, v.label],
        ]);
      })
      .toList(growable: false);
}
