import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/period_filter.dart';
import 'app_filter_panel_components.dart';

/// Sección reutilizable de filtro por período (`Todas`, `Hoy`, `Semana`,
/// `Mes`, `Año` y rango personalizado) para paneles `AppFilterPanelFrame`.
class AppPeriodFilterSection extends StatelessWidget {
  const AppPeriodFilterSection({
    super.key,
    required this.selected,
    required this.onChanged,
    this.timezoneId,
  });

  final PeriodFilter selected;
  final ValueChanged<PeriodFilter> onChanged;
  final String? timezoneId;

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final range = selected.resolveRange(now: now, timezoneId: timezoneId);
    final initialRange = range == null
        ? null
        : DateTimeRange(start: range.from.toLocal(), end: range.to.toLocal());
    final firstDate = DateTime(2020, 1, 1);
    final lastDate = DateTime(now.year + 1, 12, 31);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: initialRange,
      helpText: 'Seleccionar rango',
      cancelText: 'Cancelar',
      confirmText: 'Aplicar',
      saveText: 'Aplicar',
    );
    if (picked == null) return;
    onChanged(PeriodFilter.custom(picked.start, picked.end));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isCustom = selected.isCustom;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFilterSectionLabel(
          label: 'PERÍODO',
          actionLabel: selected.isActive ? 'Todas' : null,
          onAction: () => onChanged(const PeriodFilter.all()),
        ),
        const SizedBox(height: AppInsets.xs),
        AppFilterSegmentedBar<PeriodFilterKind>(
          selected: isCustom ? PeriodFilterKind.custom : selected.kind,
          options: const [
            (PeriodFilterKind.today, 'Hoy'),
            (PeriodFilterKind.thisWeek, 'Semana'),
            (PeriodFilterKind.thisMonth, 'Mes'),
            (PeriodFilterKind.thisYear, 'Año'),
          ],
          onChanged: (kind) {
            final next = switch (kind) {
              PeriodFilterKind.today => const PeriodFilter.today(),
              PeriodFilterKind.thisWeek => const PeriodFilter.thisWeek(),
              PeriodFilterKind.thisMonth => const PeriodFilter.thisMonth(),
              PeriodFilterKind.thisYear => const PeriodFilter.thisYear(),
              _ => const PeriodFilter.all(),
            };
            onChanged(next);
          },
        ),
        const SizedBox(height: AppInsets.sm),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            alignment: Alignment.centerLeft,
            foregroundColor: isCustom ? colors.primary : colors.onSurface,
            side: BorderSide(
              color: isCustom ? colors.primary : colors.outlineVariant,
            ),
            backgroundColor: isCustom
                ? colors.primary.withValues(alpha: 0.08)
                : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.button),
            ),
          ),
          onPressed: () => _pickRange(context),
          icon: const Icon(Icons.date_range_rounded, size: 18),
          label: Text(
            isCustom
                ? selected.formatLabel(
                    now: DateTime.now(),
                    timezoneId: timezoneId,
                  )
                : 'Elegir rango...',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (selected.kind == PeriodFilterKind.all) ...[
          const SizedBox(height: AppInsets.xs),
          Text(
            'Mostrando todas las fechas',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
