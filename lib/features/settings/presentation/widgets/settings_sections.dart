import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/timezone_controller.dart';
import '../views/settings_view.dart';

/// Menú resumen de Configuración en móvil.
class SettingsMobileOverview extends StatelessWidget {
  const SettingsMobileOverview({
    super.key,
    required this.activePointName,
    this.activePointTimezone,
    required this.isActivePointOpen,
    required this.pointsCount,
    required this.onSelect,
  });

  final String activePointName;
  final String? activePointTimezone;
  final bool isActivePointOpen;
  final int pointsCount;
  final ValueChanged<SettingsSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final statusAccent = activePointName.isEmpty
        ? colors.onSurfaceVariant
        : (isActivePointOpen ? custom.feedbackSuccess : custom.feedbackWarning);

    return ContentBounds(
      child: ListView(
        children: [
          AppDataListCard(
            padding: const EdgeInsets.all(AppInsets.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.button),
                  ),
                  child: Icon(
                    Icons.storefront_outlined,
                    size: 22,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: AppInsets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Punto de servicio activo',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        activePointName.isNotEmpty
                            ? activePointName
                            : 'Sin punto seleccionado',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (activePointTimezone != null)
                        Text(
                          'Zona horaria: ${formatTimezoneLabel(activePointTimezone!)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppInsets.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppInsets.sm,
                    vertical: AppInsets.xs,
                  ),
                  decoration: BoxDecoration(
                    color: statusAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActivePointOpen
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        size: 14,
                        color: statusAccent,
                      ),
                      const SizedBox(width: AppInsets.xs),
                      Text(
                        activePointName.isEmpty
                            ? 'Pendiente'
                            : (isActivePointOpen ? 'Activo' : 'Cerrado'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: statusAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppInsets.lg),
          Padding(
            padding: const EdgeInsets.only(
              left: AppInsets.xs,
              bottom: AppInsets.sm,
            ),
            child: Text(
              'Operación y datos',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          AppDataListCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _OverviewRow(
                  section: SettingsSection.servicePoints,
                  trailingLabel: '$pointsCount',
                  onTap: () => onSelect(SettingsSection.servicePoints),
                ),
                Divider(height: 1, indent: 68, color: colors.outlineVariant),
                _OverviewRow(
                  section: SettingsSection.backup,
                  onTap: () => onSelect(SettingsSection.backup),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppInsets.lg),
          Padding(
            padding: const EdgeInsets.only(
              left: AppInsets.xs,
              bottom: AppInsets.sm,
            ),
            child: Text(
              'General y preferencias',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          AppDataListCard(
            padding: EdgeInsets.zero,
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: appThemeMode,
              builder: (context, mode, _) => _OverviewRow(
                section: SettingsSection.appearance,
                trailingLabel: mode == ThemeMode.dark ? 'Oscuro' : 'Claro',
                onTap: () => onSelect(SettingsSection.appearance),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({
    required this.section,
    required this.onTap,
    this.trailingLabel,
  });

  final SettingsSection section;
  final VoidCallback onTap;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppInsets.md,
        vertical: AppInsets.xs,
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        child: Icon(section.icon, size: 20, color: colors.primary),
      ),
      title: Text(
        section.title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        section.subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppInsets.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                trailingLabel!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const SizedBox(width: AppInsets.xs),
          Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}
