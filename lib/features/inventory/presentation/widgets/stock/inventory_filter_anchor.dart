import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/inventory_item.dart';

/// Filtro de alcance para Existencias:
/// - [inPoint]: productos con al menos una compra/movimiento en el punto (default).
/// - [withStock]: solo productos con stock total mayor a cero.
/// - [allCatalog]: todo el catálogo activo, incluso sin compra previa.
enum InventoryStockFilter { inPoint, withStock, allCatalog }

/// Panel de filtros adaptativo para el Dashboard de Inventario (existencias y categoría).
/// Recalcula los contadores dentro del panel para reflejar cada selección en vivo.
class InventoryFilterAnchor extends StatelessWidget {
  const InventoryFilterAnchor({
    super.key,
    required this.activeCategories,
    required this.allItems,
    required this.stockFilter,
    required this.selectedCategoryIds,
    required this.onStockFilterChanged,
    required this.onCategoriesChanged,
    required this.onClearAll,
  });

  final List<Category> activeCategories;
  final List<InventoryItem> allItems;
  final InventoryStockFilter stockFilter;
  final Set<String> selectedCategoryIds;
  final ValueChanged<InventoryStockFilter> onStockFilterChanged;
  final ValueChanged<Set<String>> onCategoriesChanged;
  final VoidCallback onClearAll;

  int get _activeCount =>
      (selectedCategoryIds.isNotEmpty ? 1 : 0) +
      (stockFilter != InventoryStockFilter.inPoint ? 1 : 0);

  static bool matchesStockFilter(
    InventoryItem item,
    InventoryStockFilter filter,
  ) => switch (filter) {
    InventoryStockFilter.inPoint => item.hasPointStock,
    InventoryStockFilter.withStock => item.totalStock.isPositive,
    InventoryStockFilter.allCatalog => true,
  };

  @override
  Widget build(BuildContext context) {
    return AdaptiveFilterAnchor(
      activeCount: _activeCount,
      sheetTitle: 'Filtrar inventario',
      contentBuilder: (filterContext, close) {
        var localStockFilter = stockFilter;
        var localCategoryIds = {...selectedCategoryIds};

        return StatefulBuilder(
          builder: (context, setPanelState) {
            final countByCategory = <String, int>{};
            var localFilteredCount = 0;
            for (final item in allItems) {
              if (!matchesStockFilter(item, localStockFilter)) continue;
              countByCategory[item.product.categoryId] =
                  (countByCategory[item.product.categoryId] ?? 0) + 1;
              if (localCategoryIds.isEmpty ||
                  localCategoryIds.contains(item.product.categoryId)) {
                localFilteredCount++;
              }
            }
            final localActiveCount =
                (localCategoryIds.isNotEmpty ? 1 : 0) +
                (localStockFilter != InventoryStockFilter.inPoint ? 1 : 0);

            return AppFilterPanelFrame(
              title: 'Filtros',
              activeCount: localActiveCount,
              filteredCount: localFilteredCount,
              totalCount: allItems.length,
              onClearAll: () {
                onClearAll();
                setPanelState(() {
                  localStockFilter = InventoryStockFilter.inPoint;
                  localCategoryIds = <String>{};
                });
              },
              onClose: close,
              children: [
                const AppFilterSectionLabel(label: 'Existencias'),
                const SizedBox(height: AppInsets.sm),
                AppFilterSegmentedBar<InventoryStockFilter>(
                  selected: localStockFilter,
                  options: const [
                    (InventoryStockFilter.inPoint, 'En punto'),
                    (InventoryStockFilter.withStock, 'Con stock'),
                    (InventoryStockFilter.allCatalog, 'Catálogo'),
                  ],
                  onChanged: (value) {
                    onStockFilterChanged(value);
                    setPanelState(() => localStockFilter = value);
                  },
                ),
                if (activeCategories.isNotEmpty) ...[
                  const SizedBox(height: AppInsets.lg),
                  AppFilterSectionLabel(
                    label: 'Categoría',
                    actionLabel: localCategoryIds.isNotEmpty ? 'Todas' : null,
                    onAction: () {
                      onCategoriesChanged(const {});
                      setPanelState(() => localCategoryIds = <String>{});
                    },
                  ),
                  const SizedBox(height: AppInsets.xs),
                  for (final category in activeCategories)
                    AppFilterCheckRow(
                      label: category.name,
                      count: countByCategory[category.id] ?? 0,
                      checked: localCategoryIds.contains(category.id),
                      onTap: () {
                        final next = {...localCategoryIds};
                        if (!next.add(category.id)) {
                          next.remove(category.id);
                        }
                        onCategoriesChanged(next);
                        setPanelState(() => localCategoryIds = next);
                      },
                    ),
                ],
              ],
            );
          },
        );
      },
    );
  }
}
