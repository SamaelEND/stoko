import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/timezone_controller.dart';

/// Resumen general de solo lectura para escritorio en Configuración:
/// muestra métricas de puntos de servicio, último respaldo y apariencia actual sin enlaces de acción.
class SettingsDesktopOverview extends StatelessWidget {
  const SettingsDesktopOverview({
    super.key,
    required this.activePointName,
    this.activePointTimezone,
    required this.isActivePointOpen,
    required this.pointsCount,
    required this.activePointsCount,
    required this.lastBackupAt,
    required this.isBackupLoading,
  });

  final String activePointName;
  final String? activePointTimezone;
  final bool isActivePointOpen;
  final int pointsCount;
  final int activePointsCount;
  final DateTime? lastBackupAt;
  final bool isBackupLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final isReady = pointsCount > 0;
    final backupText = isBackupLoading
        ? 'Cargando…'
        : (lastBackupAt != null
              ? Formatters.formatDateTime(lastBackupAt!)
              : 'Sin respaldos');

    return ContentBounds(
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: AppInsets.lg),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resumen de configuración',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        activePointName.isNotEmpty
                            ? 'Estado actual de $activePointName. Usa el menú lateral para editar cada módulo.'
                            : 'Estado actual de la aplicación. Usa el menú lateral para editar cada módulo.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppInsets.md),
                _StatusBadge(
                  icon: isReady
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
                  label: isReady
                      ? 'Lista para operar'
                      : 'Configuración pendiente',
                  accent: isReady
                      ? custom.feedbackSuccess
                      : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppInsets.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final themeCard = ValueListenableBuilder<ThemeMode>(
                valueListenable: appThemeMode,
                builder: (context, mode, _) {
                  final label = mode == ThemeMode.dark ? 'Oscuro' : 'Claro';
                  return _SummaryMetricCard(
                    icon: Icons.palette_outlined,
                    value: label,
                    title: 'Apariencia actual',
                    badgeLabel: 'Tema activo',
                    badgeAccent: custom.feedbackInfo,
                  );
                },
              );

              final pointsCard = _SummaryMetricCard(
                icon: Icons.storefront_outlined,
                value: '$pointsCount',
                title: 'Puntos de servicio ($activePointsCount activos)',
                badgeLabel: pointsCount > 0 ? 'Configurado' : 'Sin puntos',
                badgeAccent: pointsCount > 0
                    ? custom.feedbackSuccess
                    : colors.onSurfaceVariant,
              );

              final backupCard = _SummaryMetricCard(
                icon: Icons.backup_outlined,
                value: backupText,
                title: 'Último respaldo SQLite',
                badgeLabel: lastBackupAt != null ? 'Respaldado' : 'Pendiente',
                badgeAccent: lastBackupAt != null
                    ? custom.feedbackSuccess
                    : custom.feedbackWarning,
              );

              if (constraints.maxWidth < 720) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    pointsCard,
                    const SizedBox(height: AppInsets.md),
                    backupCard,
                    const SizedBox(height: AppInsets.md),
                    themeCard,
                  ],
                );
              }

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: pointsCard),
                    const SizedBox(width: AppInsets.md),
                    Expanded(child: backupCard),
                    const SizedBox(width: AppInsets.md),
                    Expanded(child: themeCard),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppInsets.lg),
          AppDataListCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppInsets.lg,
                    vertical: AppInsets.md,
                  ),
                  child: Text(
                    'Parámetros generales',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Divider(height: 1, color: colors.outlineVariant),
                _ParameterRow(
                  label: 'Punto de servicio activo',
                  value: activePointName.isNotEmpty
                      ? '$activePointName (${isActivePointOpen ? 'Activo' : 'Cerrado'})'
                      : 'Sin punto seleccionado',
                ),
                Divider(height: 1, color: colors.outlineVariant),
                _ParameterRow(
                  label: 'Zona horaria del punto activo',
                  value: activePointTimezone != null
                      ? formatTimezoneLabel(activePointTimezone!)
                      : 'Sin punto seleccionado',
                ),
                Divider(height: 1, color: colors.outlineVariant),
                _ParameterRow(
                  label: 'Puntos de servicio registrados',
                  value: '$pointsCount ($activePointsCount activos)',
                ),
                Divider(height: 1, color: colors.outlineVariant),
                _ParameterRow(label: 'Último respaldo', value: backupText),
                Divider(height: 1, color: colors.outlineVariant),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: appThemeMode,
                  builder: (context, mode, _) => _ParameterRow(
                    label: 'Tema de la interfaz',
                    value: mode == ThemeMode.dark ? 'Oscuro' : 'Claro',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.icon,
    required this.value,
    required this.title,
    required this.badgeLabel,
    required this.badgeAccent,
  });

  final IconData icon;
  final String value;
  final String title;
  final String badgeLabel;
  final Color badgeAccent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDataListCard(
      padding: const EdgeInsets.all(AppInsets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.button),
                ),
                child: Icon(icon, size: 20, color: colors.primary),
              ),
              const SizedBox(width: AppInsets.sm),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _StatusBadge(
                    label: badgeLabel,
                    accent: badgeAccent,
                    compact: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppInsets.md),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppInsets.xs),
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    this.icon,
    required this.label,
    required this.accent,
    this.compact = false,
  });

  final IconData? icon;
  final String label;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppInsets.sm : AppInsets.md,
        vertical: compact ? 3 : 6,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: accent),
            const SizedBox(width: AppInsets.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (compact
                          ? theme.textTheme.labelSmall
                          : theme.textTheme.labelMedium)
                      ?.copyWith(color: accent, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParameterRow extends StatelessWidget {
  const _ParameterRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.lg,
        vertical: AppInsets.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
