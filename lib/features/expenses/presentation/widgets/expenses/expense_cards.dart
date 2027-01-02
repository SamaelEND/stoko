import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/expense_summary.dart';

/// Tarjeta de resumen del período activo: total gastado, conteo y desglose
/// por categoría en chips compactos.
class ExpenseSummaryCard extends StatelessWidget {
  const ExpenseSummaryCard({
    super.key,
    required this.summary,
    required this.periodLabel,
  });

  final ExpenseSummary? summary;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final data = summary;
    final totalText = Formatters.formatMoney(data?.totalAmount ?? Money.zero);
    final count = data?.count ?? 0;
    final byCategory = data?.byCategory ?? const <ExpenseCategoryTotal>[];
    final countLabel = count == 1 ? 'gasto' : 'gastos';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppInsets.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppInsets.sm),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.button),
                  ),
                  child: Icon(
                    Icons.payments_outlined,
                    color: colors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppInsets.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total · $periodLabel',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        totalText,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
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
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    '$count $countLabel',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (byCategory.isNotEmpty) ...[
              const SizedBox(height: AppInsets.md),
              Wrap(
                spacing: AppInsets.xs,
                runSpacing: AppInsets.xs,
                children: [
                  for (final item in byCategory)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.sm,
                        vertical: AppInsets.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadii.chip),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        '${item.categoryName} ${Formatters.formatMoney(item.totalAmount)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tarjeta compacta de gasto para listas móviles.
class ExpenseCard extends StatelessWidget {
  const ExpenseCard({
    super.key,
    required this.expense,
    this.timezoneId,
    required this.onTap,
  });

  final Expense expense;
  final String? timezoneId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDataListCard(
      onTap: onTap,
      minHeight: 76,
      padding: const EdgeInsets.all(AppInsets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  expense.concept,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              Text(
                Formatters.formatMoney(expense.amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.sm,
            runSpacing: AppInsets.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetaItem(
                icon: Icons.category_outlined,
                label: expense.categoryName,
              ),
              _MetaItem(
                icon: Icons.event_outlined,
                label: Formatters.formatDateTime(
                  expense.createdAt,
                  timezoneId: timezoneId,
                ),
              ),
              if (expense.personName != null)
                _MetaItem(
                  icon: Icons.person_outline_rounded,
                  label: expense.personName!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: colors.onSurfaceVariant),
        const SizedBox(width: AppInsets.xs / 2),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
