import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/day_filter.dart';
import 'app_filter_panel_components.dart';

/// Sección reutilizable de filtro por un solo día calendario (`Todas`, `Hoy`,
/// `Ayer` y selector `Elegir fecha`) para paneles `AppFilterPanelFrame`.
class AppDateFilterSection extends StatelessWidget {
  const AppDateFilterSection({
    super.key,
    required this.selected,
    required this.onChanged,
    this.timezoneId,
  });

  final DayFilter selected;
  final ValueChanged<DayFilter> onChanged;
  final String? timezoneId;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final initial =
        selected.resolveTargetDay(now: now, timezoneId: timezoneId) ??
        DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(2020, 1, 1);
    final lastDate = DateTime(now.year + 1, 12, 31);
    final clampedInitial = initial.isBefore(firstDate)
        ? firstDate
        : (initial.isAfter(lastDate) ? lastDate : initial);

    final picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Seleccionar fecha',
      cancelText: 'Cancelar',
      confirmText: 'Aplicar',
    );
    if (picked == null) return;
    onChanged(DayFilter.custom(picked));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isCustom = selected.kind == DayFilterKind.custom;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFilterSectionLabel(
          label: 'FECHA',
          actionLabel: selected.isActive ? 'Todas' : null,
          onAction: () => onChanged(const DayFilter.all()),
        ),
        const SizedBox(height: AppInsets.xs),
        AppFilterSegmentedBar<DayFilterKind>(
          selected: isCustom ? DayFilterKind.custom : selected.kind,
          options: const [
            (DayFilterKind.all, 'Todas'),
            (DayFilterKind.today, 'Hoy'),
            (DayFilterKind.yesterday, 'Ayer'),
          ],
          onChanged: (kind) {
            final next = switch (kind) {
              DayFilterKind.today => const DayFilter.today(),
              DayFilterKind.yesterday => const DayFilter.yesterday(),
              _ => const DayFilter.all(),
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
          onPressed: () => _pickDate(context),
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(
            isCustom
                ? 'Fecha: ${selected.formatLabel(timezoneId: timezoneId)}'
                : 'Elegir fecha...',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
