import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../inventory/domain/entities/category.dart';

/// Panel de filtros adaptativo para el catálogo vendible del punto (categoría).
class SalesFilterAnchor extends StatelessWidget {
  const SalesFilterAnchor({
    super.key,
    required this.activeCount,
    required this.selectedCategoryIds,
    required this.activeCategories,
    required this.countByCategory,
    required this.filteredCount,
    required this.totalCount,
    required this.onCategoriesChanged,
    required this.onClearAll,
  });

  final int activeCount;
  final Set<String> selectedCategoryIds;
  final List<Category> activeCategories;
  final Map<String, int> countByCategory;
  final int filteredCount;
  final int totalCount;
  final ValueChanged<Set<String>> onCategoriesChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return AdaptiveFilterAnchor(
      activeCount: activeCount,
      sheetTitle: 'Filtrar productos',
      contentBuilder: (filterContext, close) {
        var localCategoryIds = {...selectedCategoryIds};
        return StatefulBuilder(
          builder: (context, setPanelState) {
            final localActiveCount = localCategoryIds.isNotEmpty ? 1 : 0;
            return AppFilterPanelFrame(
              title: 'Filtros',
              activeCount: localActiveCount,
              filteredCount: filteredCount,
              totalCount: totalCount,
              onClearAll: () {
                onClearAll();
                setPanelState(() {
                  localCategoryIds = <String>{};
                });
              },
              onClose: close,
              children: [
                if (activeCategories.isNotEmpty) ...[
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
