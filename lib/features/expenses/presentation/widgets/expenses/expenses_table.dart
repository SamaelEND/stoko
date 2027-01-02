import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../domain/entities/expense.dart';

/// Tabla de escritorio/tablet con el historial de gastos del filtro activo.
class ExpensesTable extends StatelessWidget {
  const ExpensesTable({
    super.key,
    required this.expenses,
    this.timezoneId,
    required this.onTap,
  });

  final List<Expense> expenses;
  final String? timezoneId;
  final ValueChanged<Expense> onTap;

  @override
  Widget build(BuildContext context) {
    return AppDataTableCard(
      columns: const [
        DataColumn(label: Text('Concepto')),
        DataColumn(label: Text('Categoría')),
        DataColumn(label: Text('Monto'), numeric: true),
        DataColumn(label: Text('Gastó')),
        DataColumn(label: Text('Registró')),
        DataColumn(label: Text('Fecha')),
      ],
      rows: [
        for (final expense in expenses)
          DataRow(
            onSelectChanged: (_) => onTap(expense),
            cells: [
              DataCell(
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Text(
                    expense.concept,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(Text(expense.categoryName)),
              DataCell(Text(Formatters.formatMoney(expense.amount))),
              DataCell(Text(expense.personName ?? '—')),
              DataCell(Text(expense.registeredByName ?? '—')),
              DataCell(
                Text(
                  Formatters.formatDateTime(
                    expense.createdAt,
                    timezoneId: timezoneId,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
