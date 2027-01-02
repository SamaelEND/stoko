import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/responsive.dart';

/// Marco común para paneles de filtros mostrados en popover o bottom sheet.
class AppFilterPanelFrame extends StatelessWidget {
  const AppFilterPanelFrame({
    super.key,
    required this.title,
    required this.activeCount,
    required this.filteredCount,
    required this.totalCount,
    required this.onClearAll,
    required this.onClose,
    required this.children,
  });

  final String title;
  final int activeCount;
  final int filteredCount;
  final int totalCount;
  final VoidCallback onClearAll;
  final VoidCallback onClose;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSheet = context.isCompact;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppInsets.lg,
            isSheet ? 0 : AppInsets.sm,
            AppInsets.sm,
            isSheet ? AppInsets.xs : AppInsets.sm,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: isSheet ? 36 : 44),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Mantiene altura constante del encabezado al aparecer o desaparecer.
                Visibility(
                  visible: activeCount > 0,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                    onPressed: activeCount > 0 ? onClearAll : null,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.sm,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Limpiar todo'),
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: colors.outlineVariant),
        Flexible(
          child: SingleChildScrollView(
            primary: false,
            padding: const EdgeInsets.symmetric(
              horizontal: AppInsets.lg,
              vertical: AppInsets.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        Divider(height: 1, color: colors.outlineVariant),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppInsets.lg,
            vertical: AppInsets.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Mostrando $filteredCount de $totalCount',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              FilledButton(onPressed: onClose, child: const Text('Listo')),
            ],
          ),
        ),
      ],
    );
  }
}

/// Encabezado de sección dentro de un panel de filtros.
class AppFilterSectionLabel extends StatelessWidget {
  const AppFilterSectionLabel({
    super.key,
    required this.label,
    this.actionLabel,
    this.onAction,
  });

  final String label;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppInsets.xs),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Barra segmentada compacta para filtros de selección única.
class AppFilterSegmentedBar<T> extends StatelessWidget {
  const AppFilterSegmentedBar({
    super.key,
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  final T selected;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppInsets.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: Row(
        children: [
          for (final (value, label) in options)
            Expanded(
              child: Material(
                color: selected == value ? colors.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadii.chip),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  onTap: () => onChanged(value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppInsets.sm,
                      horizontal: AppInsets.xs,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: selected == value
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: selected == value
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Fila con checkbox, etiqueta y contador para filtros de selección.
class AppFilterCheckRow extends StatelessWidget {
  const AppFilterCheckRow({
    super.key,
    this.icon,
    required this.label,
    required this.count,
    required this.checked,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final int count;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.chip),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppInsets.xs),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: checked,
                  onChanged: (_) => onTap(),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              if (icon != null) ...[
                Icon(icon, size: 18, color: colors.onSurfaceVariant),
                const SizedBox(width: AppInsets.xs),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              Text(
                '$count',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sección desplegable tipo acordeón para paneles de filtros y modales de
/// exportación. Diseñada para usarse en modo exclusivo (solo una abierta a la vez).
class AppFilterAccordionSection extends StatelessWidget {
  const AppFilterAccordionSection({
    super.key,
    required this.title,
    required this.isExpanded,
    required this.onToggle,
    this.selectedCount = 0,
    this.selectedSummary,
    this.actionLabel,
    this.onAction,
    required this.children,
  });

  final String title;
  final bool isExpanded;
  final VoidCallback onToggle;
  final int selectedCount;
  final String? selectedSummary;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badgeText =
        selectedSummary ?? (selectedCount > 0 ? '$selectedCount' : null);

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.field),
        border: Border.all(
          color: isExpanded
              ? colors.primary.withValues(alpha: 0.45)
              : colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppInsets.md,
                  vertical: AppInsets.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isExpanded ? colors.primary : colors.onSurface,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badgeText != null) ...[
                      const SizedBox(width: AppInsets.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppInsets.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          badgeText,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: AppInsets.xs),
                    Icon(
                      isExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: isExpanded
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(height: 1, color: colors.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppInsets.md,
                AppInsets.xs,
                AppInsets.md,
                AppInsets.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (actionLabel != null && onAction != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppInsets.xs,
                          ),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: onAction,
                        child: Text(
                          actionLabel!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ...children,
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
