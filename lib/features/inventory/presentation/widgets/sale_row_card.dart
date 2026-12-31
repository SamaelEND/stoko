import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../catalogs/domain/entities/category.dart';
import '../../../reports/domain/entities/movement_log_entry.dart';
import '../../domain/entities/movement_type.dart';

/// Panel de filtros adaptativo para el listado de ventas del turno actual (estado y categoría).
class SalesFilterAnchor extends StatelessWidget {
  const SalesFilterAnchor({
    super.key,
    required this.activeCount,
    required this.includeVoided,
    required this.selectedCategoryIds,
    required this.activeCategories,
    required this.countByCategory,
    required this.filteredCount,
    required this.totalCount,
    required this.onIncludeVoidedChanged,
    required this.onCategoriesChanged,
    required this.onClearAll,
  });

  final int activeCount;
  final bool includeVoided;
  final Set<int> selectedCategoryIds;
  final List<Category> activeCategories;
  final Map<int, int> countByCategory;
  final int filteredCount;
  final int totalCount;
  final ValueChanged<bool> onIncludeVoidedChanged;
  final ValueChanged<Set<int>> onCategoriesChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return AdaptiveFilterAnchor(
      activeCount: activeCount,
      sheetTitle: 'Filtrar ventas',
      contentBuilder: (filterContext, close) {
        var localIncludeVoided = includeVoided;
        var localCategoryIds = {...selectedCategoryIds};
        return StatefulBuilder(
          builder: (context, setPanelState) {
            final localActiveCount =
                (localCategoryIds.isNotEmpty ? 1 : 0) +
                (localIncludeVoided ? 1 : 0);
            return AppFilterPanelFrame(
              title: 'Filtros',
              activeCount: localActiveCount,
              filteredCount: filteredCount,
              totalCount: totalCount,
              onClearAll: () {
                onClearAll();
                setPanelState(() {
                  localIncludeVoided = false;
                  localCategoryIds = <int>{};
                });
              },
              onClose: close,
              children: [
                const AppFilterSectionLabel(label: 'ESTADO'),
                const SizedBox(height: AppInsets.sm),
                AppFilterSegmentedBar<bool>(
                  selected: localIncludeVoided,
                  options: const [
                    (false, 'Solo vigentes'),
                    (true, 'Incluir anuladas'),
                  ],
                  onChanged: (value) {
                    onIncludeVoidedChanged(value);
                    setPanelState(() => localIncludeVoided = value);
                  },
                ),
                if (activeCategories.isNotEmpty) ...[
                  const SizedBox(height: AppInsets.lg),
                  AppFilterSectionLabel(
                    label: 'CATEGORÍA',
                    actionLabel: localCategoryIds.isNotEmpty ? 'Todas' : null,
                    onAction: () {
                      onCategoriesChanged(const {});
                      setPanelState(() => localCategoryIds = <int>{});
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

/// Fila de tarjeta para el listado de ventas registradas en el punto activo.
class SaleRowCard extends StatelessWidget {
  const SaleRowCard({
    super.key,
    required this.entry,
    required this.canVoid,
    required this.onVoid,
  });

  final MovementLogEntry entry;
  final bool canVoid;
  final VoidCallback onVoid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final movement = entry.movement;
    final product = entry.product;
    final isVoided = movement.isVoided;
    final isReturn = movement.type == MovementType.customerReturn;
    final accent = isVoided
        ? colors.error
        : (isReturn ? custom.feedbackWarning : custom.feedbackSuccess);
    final qtyText =
        '${movement.quantity.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}';

    return AppDataListCard(
      padding: const EdgeInsets.all(AppInsets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.chip),
            ),
            child: Icon(
              isVoided
                  ? Icons.cancel_outlined
                  : (isReturn
                        ? Icons.assignment_return_outlined
                        : Icons.point_of_sale_rounded),
              size: 20,
              color: accent,
            ),
          ),
          const SizedBox(width: AppInsets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: isVoided ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppInsets.xs),
                Wrap(
                  spacing: AppInsets.sm,
                  runSpacing: AppInsets.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      qtyText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    Text(
                      '· ${entry.person?.displayName ?? 'Cliente general'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '· ${Formatters.formatDateTime(movement.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (movement.totalCost != null)
                      Text(
                        '· ${Formatters.formatMoney(movement.totalCost!)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: custom.feedbackSuccess,
                        ),
                      ),
                    if (isReturn)
                      Text(
                        '· Devolución',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: custom.feedbackWarning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (isVoided)
                      Text(
                        '· Anulada',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                if (movement.note != null &&
                    movement.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    movement.note!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (canVoid)
            IconButton(
              tooltip: 'Anular venta',
              onPressed: onVoid,
              icon: Icon(Icons.undo_rounded, color: colors.error),
            ),
        ],
      ),
    );
  }
}

const String _showSalesListPrefsKey = 'stoko_show_sales_list';

/// Lee de `SharedPreferences` si el usuario dejó visible la lista de ventas.
Future<bool> loadShowSalesListPreference() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_showSalesListPrefsKey) ?? false;
  } catch (_) {
    return false;
  }
}

/// Persiste en `SharedPreferences` si la lista de ventas queda visible u oculta.
Future<void> saveShowSalesListPreference(bool visible) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showSalesListPrefsKey, visible);
  } catch (_) {
    // Ignora en entornos de prueba sin canal de preferencias.
  }
}

/// Vista compacta cuando la lista de ventas está oculta por defecto.
class SalesListHiddenPlaceholder extends StatelessWidget {
  const SalesListHiddenPlaceholder({
    super.key,
    required this.servicePointName,
    required this.activeSalesCount,
    required this.onShowSales,
  });

  final String servicePointName;
  final int activeSalesCount;
  final VoidCallback onShowSales;

  @override
  Widget build(BuildContext context) {
    final subtitle = activeSalesCount == 0
        ? 'Aún no hay ventas registradas en $servicePointName.'
        : activeSalesCount == 1
        ? 'Hay 1 venta registrada en $servicePointName.'
        : 'Hay $activeSalesCount ventas registradas en $servicePointName.';

    return ListView(
      children: [
        GenericEmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Lista de ventas oculta',
          subtitle: subtitle,
          actionLabel: 'Mostrar ventas',
          onAction: onShowSales,
        ),
      ],
    );
  }
}

/// Botones de acción de escritorio para la cabecera de Ventas:
/// - Acción principal visible: `Nueva venta`.
/// - Menú de tres puntos (`⋮`): `Devolución de cliente`, `Uso interno`,
///   `Historial de ventas`, `Ocultar ventas` y `Cerrar sesión`.
List<Widget> buildSalesDesktopHeaderActions({
  required VoidCallback? onNewSale,
  VoidCallback? onCustomerReturn,
  required VoidCallback? onInternalUse,
  VoidCallback? onOpenSalesHistory,
  VoidCallback? onHideSales,
  VoidCallback? onCloseSession,
}) {
  final menuActions = <AppPopoverAction>[
    if (onCustomerReturn != null)
      AppPopoverAction(
        icon: Icons.assignment_return_outlined,
        title: 'Devolución de cliente',
        onTap: onCustomerReturn,
      ),
    AppPopoverAction(
      icon: Icons.person_outline_rounded,
      title: 'Uso interno',
      onTap: onInternalUse,
    ),
    if (onOpenSalesHistory != null)
      AppPopoverAction(
        icon: Icons.history_rounded,
        title: 'Historial de ventas',
        onTap: onOpenSalesHistory,
      ),
    if (onHideSales != null)
      AppPopoverAction(
        icon: Icons.visibility_off_outlined,
        title: 'Ocultar ventas',
        onTap: onHideSales,
      ),
    if (onCloseSession != null)
      AppPopoverAction(
        icon: Icons.stop_circle_outlined,
        title: 'Cerrar sesión',
        onTap: onCloseSession,
        isDestructive: true,
      ),
  ];

  return [
    FilledButton.icon(
      onPressed: onNewSale,
      icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
      label: const Text('Nueva venta'),
    ),
    AppActionPopover(
      headerLabel: 'Más opciones',
      actions: menuActions,
      triggerBuilder: (context, controller) => IconButton(
        tooltip: 'Más opciones',
        icon: const Icon(Icons.more_vert_rounded),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    ),
  ];
}

/// Menú móvil de acciones rápidas para la cabecera de Ventas (`⋮`).
Widget buildSalesMobileOverflowMenu({
  required VoidCallback? onNewSale,
  VoidCallback? onCustomerReturn,
  required VoidCallback? onInternalUse,
  VoidCallback? onOpenSalesHistory,
  VoidCallback? onHideSales,
  VoidCallback? onCloseSession,
}) {
  return AppActionPopover(
    headerLabel: 'Acciones',
    actions: [
      AppPopoverAction(
        icon: Icons.add_shopping_cart_rounded,
        title: 'Nueva venta',
        onTap: onNewSale,
      ),
      if (onCustomerReturn != null)
        AppPopoverAction(
          icon: Icons.assignment_return_outlined,
          title: 'Devolución de cliente',
          onTap: onCustomerReturn,
        ),
      AppPopoverAction(
        icon: Icons.person_outline_rounded,
        title: 'Uso interno',
        onTap: onInternalUse,
      ),
      if (onOpenSalesHistory != null)
        AppPopoverAction(
          icon: Icons.history_rounded,
          title: 'Historial de ventas',
          onTap: onOpenSalesHistory,
        ),
      if (onHideSales != null)
        AppPopoverAction(
          icon: Icons.visibility_off_outlined,
          title: 'Ocultar ventas',
          onTap: onHideSales,
        ),
      if (onCloseSession != null)
        AppPopoverAction(
          icon: Icons.stop_circle_outlined,
          title: 'Cerrar sesión',
          onTap: onCloseSession,
          isDestructive: true,
        ),
    ],
    triggerBuilder: (context, controller) => IconButton(
      tooltip: 'Más opciones',
      icon: const Icon(Icons.more_vert_rounded),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
  );
}
