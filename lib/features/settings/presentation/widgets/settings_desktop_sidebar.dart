import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../views/settings_view.dart';

/// Barra lateral del módulo de Configuración en tablet/escritorio.
/// Soporta modo extendido (`256 dp`) y modo rail colapsado (`76 dp`) igual que
/// el sidebar principal de operación (`AppDesktopSidebar`).
class SettingsDesktopSidebar extends StatelessWidget {
  const SettingsDesktopSidebar({
    super.key,
    required this.selected,
    required this.activePointName,
    required this.pointsCount,
    required this.onSelect,
    required this.onBackToOperations,
    this.extended = true,
    this.inDrawer = false,
    this.onToggleExtended,
  });

  final SettingsSection? selected;
  final String activePointName;
  final int pointsCount;
  final ValueChanged<SettingsSection?> onSelect;
  final VoidCallback onBackToOperations;
  final bool extended;
  final bool inDrawer;
  final VoidCallback? onToggleExtended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: extended ? 256 : 76,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: inDrawer
            ? null
            : Border(right: BorderSide(color: colors.outlineVariant)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showExtended = extended && constraints.maxWidth >= 200;
          return showExtended
              ? _buildExtended(context, theme, colors)
              : _buildRail(context, theme, colors);
        },
      ),
    );
  }

  Widget _buildExtended(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return ListView(
      padding: const EdgeInsets.all(AppInsets.md),
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onBackToOperations,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text(
                  'Volver a operación',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (onToggleExtended != null) ...[
              const SizedBox(width: AppInsets.xs),
              IconButton(
                tooltip: inDrawer ? 'Cerrar menú' : 'Contraer menú',
                onPressed: onToggleExtended,
                icon: Icon(
                  inDrawer ? Icons.close_rounded : Icons.menu_open_rounded,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppInsets.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppInsets.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configuración',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (activePointName.isNotEmpty)
                Text(
                  activePointName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppInsets.md),
        const Divider(height: 1),
        const SizedBox(height: AppInsets.sm),
        _SidebarItem(
          icon: Icons.space_dashboard_outlined,
          label: 'Resumen general',
          selected: selected == null,
          onTap: () => onSelect(null),
        ),
        const SizedBox(height: AppInsets.md),
        const _SidebarGroupLabel(label: 'OPERACIÓN Y DATOS'),
        const SizedBox(height: AppInsets.xs),
        _SidebarItem(
          icon: SettingsSection.servicePoints.icon,
          label: SettingsSection.servicePoints.title,
          count: pointsCount,
          selected: selected == SettingsSection.servicePoints,
          onTap: () => onSelect(SettingsSection.servicePoints),
        ),
        const SizedBox(height: AppInsets.xs),
        _SidebarItem(
          icon: SettingsSection.backup.icon,
          label: SettingsSection.backup.title,
          selected: selected == SettingsSection.backup,
          onTap: () => onSelect(SettingsSection.backup),
        ),
        const SizedBox(height: AppInsets.md),
        const _SidebarGroupLabel(label: 'GENERAL Y PREFERENCIAS'),
        const SizedBox(height: AppInsets.xs),
        _SidebarItem(
          icon: SettingsSection.appearance.icon,
          label: SettingsSection.appearance.title,
          selected: selected == SettingsSection.appearance,
          onTap: () => onSelect(SettingsSection.appearance),
        ),
      ],
    );
  }

  Widget _buildRail(BuildContext context, ThemeData theme, ColorScheme colors) {
    return Column(
      children: [
        const SizedBox(height: AppInsets.sm),
        if (onToggleExtended != null)
          IconButton(
            tooltip: 'Expandir menú de Configuración',
            onPressed: onToggleExtended,
            icon: Icon(Icons.menu_rounded, color: colors.onSurfaceVariant),
          ),
        const SizedBox(height: AppInsets.xs),
        _RailSettingsItem(
          icon: Icons.arrow_back_rounded,
          label: 'Volver',
          tooltip: 'Volver a operación',
          selected: false,
          onTap: onBackToOperations,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppInsets.sm,
            vertical: AppInsets.xs,
          ),
          child: Divider(height: 1),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppInsets.xs,
              vertical: AppInsets.xs,
            ),
            children: [
              _RailSettingsItem(
                icon: Icons.space_dashboard_outlined,
                label: 'Resumen',
                tooltip: 'Resumen general',
                selected: selected == null,
                onTap: () => onSelect(null),
              ),
              const SizedBox(height: AppInsets.xs),
              _RailSettingsItem(
                icon: SettingsSection.servicePoints.icon,
                label: 'Puntos',
                tooltip: SettingsSection.servicePoints.title,
                selected: selected == SettingsSection.servicePoints,
                onTap: () => onSelect(SettingsSection.servicePoints),
              ),
              const SizedBox(height: AppInsets.xs),
              _RailSettingsItem(
                icon: SettingsSection.backup.icon,
                label: 'Respaldo',
                tooltip: SettingsSection.backup.title,
                selected: selected == SettingsSection.backup,
                onTap: () => onSelect(SettingsSection.backup),
              ),
              const SizedBox(height: AppInsets.xs),
              _RailSettingsItem(
                icon: SettingsSection.appearance.icon,
                label: 'Tema',
                tooltip: SettingsSection.appearance.title,
                selected: selected == SettingsSection.appearance,
                onTap: () => onSelect(SettingsSection.appearance),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RailSettingsItem extends StatelessWidget {
  const _RailSettingsItem({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fg = selected ? colors.primary : colors.onSurfaceVariant;
    final bg = selected
        ? colors.primary.withValues(alpha: 0.12)
        : Colors.transparent;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.button),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.button),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppInsets.xs,
              vertical: AppInsets.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
  }
}

class _SidebarGroupLabel extends StatelessWidget {
  const _SidebarGroupLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppInsets.sm),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fg = selected ? colors.primary : colors.onSurfaceVariant;
    final bg = selected
        ? colors.primary.withValues(alpha: 0.12)
        : Colors.transparent;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadii.button),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.button),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppInsets.md,
            vertical: AppInsets.sm + 2,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: AppInsets.sm),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (count != null)
                Text(
                  '$count',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
