import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/category.dart';

/// Panel de filtros adaptativo del catálogo de Productos (visibilidad y categorías).
class ProductsFilterAnchor extends StatelessWidget {
  const ProductsFilterAnchor({
    super.key,
    required this.activeCount,
    required this.showInactive,
    required this.selectedCategoryIds,
    required this.selectableCategories,
    required this.countByCategory,
    required this.filteredCount,
    required this.totalCount,
    required this.onShowInactiveChanged,
    required this.onCategoriesChanged,
    required this.onClearAll,
  });

  final int activeCount;
  final bool showInactive;
  final Set<String> selectedCategoryIds;
  final List<Category> selectableCategories;
  final Map<String, int> countByCategory;
  final int filteredCount;
  final int totalCount;
  final ValueChanged<bool> onShowInactiveChanged;
  final ValueChanged<Set<String>> onCategoriesChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return AdaptiveFilterAnchor(
      activeCount: activeCount,
      sheetTitle: 'Filtrar productos',
      contentBuilder: (_, close) {
        var localShowInactive = showInactive;
        var localCategories = {...selectedCategoryIds};
        return StatefulBuilder(
          builder: (context, setPanelState) => AppFilterPanelFrame(
            title: 'Filtros',
            activeCount:
                (localShowInactive ? 1 : 0) +
                (localCategories.isNotEmpty ? 1 : 0),
            filteredCount: filteredCount,
            totalCount: totalCount,
            onClearAll: () {
              localShowInactive = false;
              localCategories = {};
              onClearAll();
              setPanelState(() {});
            },
            onClose: close,
            children: [
              const AppFilterSectionLabel(label: 'Visibilidad'),
              const SizedBox(height: AppInsets.sm),
              AppFilterSegmentedBar<bool>(
                selected: localShowInactive,
                options: const [(false, 'Solo activos'), (true, 'Todos')],
                onChanged: (value) {
                  localShowInactive = value;
                  onShowInactiveChanged(value);
                  setPanelState(() {});
                },
              ),
              if (selectableCategories.isNotEmpty) ...[
                const SizedBox(height: AppInsets.lg),
                AppFilterSectionLabel(
                  label: 'Categoría',
                  actionLabel: localCategories.isNotEmpty ? 'Todas' : null,
                  onAction: () {
                    localCategories = {};
                    onCategoriesChanged(const {});
                    setPanelState(() {});
                  },
                ),
                const SizedBox(height: AppInsets.xs),
                for (final category in selectableCategories)
                  AppFilterCheckRow(
                    label: category.name,
                    count: countByCategory[category.id] ?? 0,
                    checked: localCategories.contains(category.id),
                    onTap: () {
                      final next = {...localCategories};
                      if (!next.add(category.id)) next.remove(category.id);
                      localCategories = next;
                      onCategoriesChanged(next);
                      setPanelState(() {});
                    },
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
