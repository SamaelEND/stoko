import '../../../catalogs/domain/utils/product_sku_generator.dart';
import '../../domain/entities/inventory_item.dart';

/// Productos ofertables en el punto de venta: activos y con stock en Venta.
List<InventoryItem> sellableItemsFor(List<InventoryItem> items) {
  return items
      .where((item) => item.product.isActive && item.salesStock.isPositive)
      .toList(growable: false);
}

/// Conteo de productos vendibles por categoría para el panel de filtros.
Map<int, int> countSellableByCategory(List<InventoryItem> sellableItems) {
  final counts = <int, int>{};
  for (final item in sellableItems) {
    counts[item.product.categoryId] =
        (counts[item.product.categoryId] ?? 0) + 1;
  }
  return counts;
}

/// Aplica búsqueda por tokens (SKU, nombre, categoría, unidad) y categorías.
List<InventoryItem> filterSellableItems(
  List<InventoryItem> sellableItems, {
  required String query,
  required Set<int> categoryIds,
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
        ]);
      })
      .toList(growable: false);
}
