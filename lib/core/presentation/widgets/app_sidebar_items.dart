import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import 'app_desktop_sidebar.dart';

/// Grupo desplegable del sidebar unificado (escritorio y `Drawer` móvil).
class CollapsibleSidebarGroup extends StatelessWidget {
  const CollapsibleSidebarGroup({
    super.key,
    required this.destination,
    required this.isGroupActive,
    required this.isOpen,
    required this.extended,
    required this.isChildActive,
    required this.onToggle,
    required this.onNavigate,
  });

  final AppNavDestination destination;
  final bool isGroupActive;
  final bool isOpen;
  final bool extended;
  final bool Function(AppNavDestination child) isChildActive;
  final VoidCallback onToggle;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fgColor = isGroupActive ? colors.primary : colors.onSurfaceVariant;
    final bgColor = isGroupActive
        ? colors.primary.withValues(alpha: 0.10)
        : Colors.transparent;

    final triggerTile = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppRadii.button),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.button),
        onTap: onToggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: extended ? AppInsets.md : AppInsets.xs,
              vertical: AppInsets.sm,
            ),
            child: extended
                ? Row(
                    children: [
                      Icon(
                        isGroupActive
                            ? destination.selectedIcon
                            : destination.icon,
                        size: 22,
                        color: fgColor,
                      ),
                      const SizedBox(width: AppInsets.md),
                      Expanded(
                        child: Text(
                          destination.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: fgColor,
                            fontWeight: isGroupActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AnimatedRotation(
                        turns: isOpen ? 0.5 : 0.0,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: fgColor,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isGroupActive
                            ? destination.selectedIcon
                            : destination.icon,
                        size: 22,
                        color: fgColor,
                      ),
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        destination.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: fgColor,
                          fontWeight: isGroupActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    if (!extended) {
      // En modo colapsado despliega un menú flotante a la derecha con las sub-vistas.
      return MenuAnchor(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(6),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.card),
              side: BorderSide(color: colors.outlineVariant),
            ),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: AppInsets.xs),
          ),
        ),
        menuChildren: [
          for (final child in destination.children)
            MenuItemButton(
              onPressed: () => onNavigate(child.route),
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(196, 44)),
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(
                    horizontal: AppInsets.lg,
                    vertical: AppInsets.sm,
                  ),
                ),
              ),
              child: Text(
                child.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isChildActive(child)
                      ? colors.primary
                      : colors.onSurface,
                  fontWeight: isChildActive(child)
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
        ],
        builder: (context, controller, _) => Tooltip(
          message: destination.label,
          child: Material(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadii.button),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.button),
              onTap: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open(position: const Offset(72, 0));
                }
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppInsets.xs,
                    vertical: AppInsets.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isGroupActive
                            ? destination.selectedIcon
                            : destination.icon,
                        size: 22,
                        color: fgColor,
                      ),
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        destination.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: fgColor,
                          fontWeight: isGroupActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        triggerTile,
        AnimatedSize(
          duration: animDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: animDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeOutCubic,
            child: extended && isOpen
                ? Padding(
                    key: ValueKey('group_open_${destination.label}'),
                    padding: const EdgeInsets.only(
                      left: AppInsets.lg,
                      top: AppInsets.xs,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: colors.outlineVariant.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppInsets.sm),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final child in destination.children)
                              _SubSidebarItem(
                                label: child.label,
                                selected: isChildActive(child),
                                onTap: () => onNavigate(child.route),
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('group_closed')),
          ),
        ),
      ],
    );
  }
}

class _SubSidebarItem extends StatelessWidget {
  const _SubSidebarItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.12)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.chip),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.chip),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppInsets.md,
              vertical: AppInsets.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ítem simple del sidebar unificado (escritorio colapsable y `Drawer` móvil).
class SidebarNavItem extends StatelessWidget {
  const SidebarNavItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final AppNavDestination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fgColor = selected ? colors.primary : colors.onSurfaceVariant;
    final bgColor = selected
        ? colors.primary.withValues(alpha: 0.12)
        : Colors.transparent;

    final tile = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppRadii.button),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.button),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: extended ? AppInsets.md : AppInsets.xs,
              vertical: AppInsets.sm,
            ),
            child: extended
                ? Row(
                    children: [
                      Icon(
                        selected ? destination.selectedIcon : destination.icon,
                        size: 22,
                        color: fgColor,
                      ),
                      const SizedBox(width: AppInsets.md),
                      Expanded(
                        child: Text(
                          destination.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: fgColor,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selected ? destination.selectedIcon : destination.icon,
                        size: 22,
                        color: fgColor,
                      ),
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        destination.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: fgColor,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    if (extended) return tile;
    return Tooltip(message: destination.label, child: tile);
  }
}
