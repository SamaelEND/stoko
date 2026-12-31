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
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';

/// Panel de filtros adaptativo para el listado de ventas (estado, sesión y categoría).
class SalesFilterAnchor extends StatelessWidget {
  const SalesFilterAnchor({
    super.key,
    required this.activeCount,
    required this.includeVoided,
    required this.selectedCategoryIds,
    required this.activeCategories,
    required this.countByCategory,
    this.workSessions = const [],
    this.selectedSessionFilter,
    this.countBySessionId = const {},
    this.withoutSessionCount = 0,
    this.timezoneId,
    this.onSessionFilterChanged,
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
  final List<WorkSession> workSessions;

  /// `null` indica el comportamiento por defecto (sesión activa actual).
  final WorkSessionFilter? selectedSessionFilter;
  final Map<int, int> countBySessionId;
  final int withoutSessionCount;
  final String? timezoneId;
  final ValueChanged<WorkSessionFilter?>? onSessionFilterChanged;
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
        var localSessionFilter = selectedSessionFilter;
        return StatefulBuilder(
          builder: (context, setPanelState) {
            final localActiveCount =
                (localCategoryIds.isNotEmpty ? 1 : 0) +
                (localIncludeVoided ? 1 : 0) +
                (localSessionFilter != null ? 1 : 0);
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
                  localSessionFilter = null;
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
                if (onSessionFilterChanged != null &&
                    (workSessions.isNotEmpty || withoutSessionCount > 0)) ...[
                  const SizedBox(height: AppInsets.lg),
                  WorkSessionFilterSection(
                    sessions: workSessions,
                    selected: localSessionFilter,
                    countBySessionId: countBySessionId,
                    withoutSessionCount: withoutSessionCount,
                    allCount: totalCount,
                    showAllOption: true,
                    isAllSelected:
                        localSessionFilter != null &&
                        !localSessionFilter!.isActive,
                    resetActionLabel: 'Sesión actual',
                    onResetToDefault: () {
                      onSessionFilterChanged!(null);
                      setPanelState(() => localSessionFilter = null);
                    },
                    timezoneId: timezoneId,
                    onChanged: (filter) {
                      onSessionFilterChanged!(filter);
                      setPanelState(() => localSessionFilter = filter);
                    },
                  ),
                ],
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
              color: (isVoided ? colors.error : custom.feedbackSuccess)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.chip),
            ),
            child: Icon(
              isVoided ? Icons.cancel_outlined : Icons.point_of_sale_rounded,
              size: 20,
              color: isVoided ? colors.error : custom.feedbackSuccess,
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
/// - Menú de tres puntos (`⋮`): `Uso interno`, `Ocultar ventas` y `Cerrar sesión`.
List<Widget> buildSalesDesktopHeaderActions({
  required VoidCallback? onNewSale,
  required VoidCallback? onInternalUse,
  VoidCallback? onHideSales,
  VoidCallback? onCloseSession,
}) {
  final menuActions = <AppPopoverAction>[
    AppPopoverAction(
      icon: Icons.person_outline_rounded,
      title: 'Uso interno',
      onTap: onInternalUse,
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
  required VoidCallback? onInternalUse,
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
      AppPopoverAction(
        icon: Icons.person_outline_rounded,
        title: 'Uso interno',
        onTap: onInternalUse,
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
