import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/sheets/app_detail_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../domain/entities/expense.dart';

/// Abre el detalle del gasto (panel lateral en escritorio, pantalla completa
/// en móvil) con acciones de edición y eliminación.
Future<void> showExpenseDetailSheet({
  required BuildContext context,
  required Expense expense,
  String? timezoneId,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {
  return showAppDetailSheet<void>(
    context: context,
    builder: (sheetContext) => _ExpenseDetailContent(
      expense: expense,
      timezoneId: timezoneId,
      onEdit: () {
        Navigator.of(sheetContext).pop();
        onEdit();
      },
      onDelete: () {
        Navigator.of(sheetContext).pop();
        onDelete();
      },
    ),
  );
}

class _ExpenseDetailContent extends StatelessWidget {
  const _ExpenseDetailContent({
    required this.expense,
    required this.timezoneId,
    required this.onEdit,
    required this.onDelete,
  });

  final Expense expense;
  final String? timezoneId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDetailLayout(
      title: expense.concept,
      subtitle: '${expense.categoryCode} · ${expense.categoryName}',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            Formatters.formatMoney(expense.amount),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: AppInsets.lg),
          Text(
            'INFORMACIÓN GENERAL',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: AppInsets.sm),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(AppInsets.md),
              child: Column(
                children: [
                  _DetailRow(
                    label: 'Categoría',
                    value: '${expense.categoryCode} · ${expense.categoryName}',
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Registrado',
                    value: Formatters.formatDateTime(
                      expense.createdAt,
                      timezoneId: timezoneId,
                    ),
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Persona que gastó',
                    value: expense.personName ?? 'Sin asignar',
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Registrado por',
                    value: expense.registeredByName ?? 'Sin asignar',
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Sesión',
                    value: expense.sessionOpenedAt == null
                        ? 'Sin sesión'
                        : '${Formatters.formatDateTime(expense.sessionOpenedAt!, timezoneId: timezoneId)}${expense.sessionClosedAt == null ? ' · Abierta' : ''}',
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Notas',
                    value: expense.note?.trim().isNotEmpty == true
                        ? expense.note!
                        : 'Sin notas',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: Wrap(
        alignment: WrapAlignment.end,
        spacing: AppInsets.sm,
        runSpacing: AppInsets.sm,
        children: [
          OutlinedButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('Eliminar'),
            style: OutlinedButton.styleFrom(foregroundColor: colors.error),
          ),
          FilledButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Editar'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppInsets.sm),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
