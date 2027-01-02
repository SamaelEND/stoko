import '../../../catalogs/domain/utils/product_sku_generator.dart';
import '../../domain/entities/inventory_item.dart';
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

/// Proyecta los productos filtrados a tarjetas vendibles: si el producto tiene
/// variantes activas muestra cada variante; en caso contrario, el producto base.
List<SellableEntry> expandSellableEntries(
  List<InventoryItem> items, {
  String query = '',
}) {
  final normalized = query.trim().toLowerCase();
  final entries = <SellableEntry>[];
  for (final item in items) {
    final activeVariants = item.product.activeVariants;
    if (activeVariants.isEmpty) {
      entries.add(SellableEntry(item: item));
      continue;
    }
    for (final variant in activeVariants) {
      if (item.product.trackStockByVariant &&
          !(item.salesStockFor(variant).isPositive ||
              item.warehouseStockFor(variant).isPositive)) {
        continue;
      }
      if (normalized.isNotEmpty &&
          !ProductSkuGenerator.matchesSearchTokens(normalized, [
            item.product.sku,
            item.product.name,
            variant.sku,
            variant.label,
            item.categoryName,
            item.product.baseUnit,
          ])) {
        continue;
      }
      entries.add(SellableEntry(item: item, variant: variant));
    }
  }
  return entries;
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

/// Aplica búsqueda por tokens (SKU, nombre, variante, categoría, unidad) y categorías.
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
          for (final v in item.product.activeVariants) ...[v.sku, v.label],
        ]);
      })
      .toList(growable: false);
}
