import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../domain/entities/reconciliation_snapshot.dart';
import '../report_detail_page.dart';

/// Sección del historial de cortes guardados (tanto por producto como por categoría).
class ReconciliationHistorySection extends StatelessWidget {
  const ReconciliationHistorySection({
    super.key,
    required this.snapshots,
    this.hasRows = false,
    this.onOpenCategoryReconciliation,
    this.embedded = false,
  });

  final List<ReconciliationSnapshot> snapshots;
  final bool hasRows;
  final VoidCallback? onOpenCategoryReconciliation;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final canCreateSnapshot = onOpenCategoryReconciliation != null && hasRows;

    final content = ListView(
      shrinkWrap: embedded,
      physics: embedded ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.only(bottom: embedded ? 0 : AppInsets.xl),
      children: [
        if (!embedded) ...[
          Row(
            children: [
              Icon(Icons.history_rounded, size: 20, color: colors.primary),
              const SizedBox(width: AppInsets.sm),
              Expanded(
                child: Text(
                  'Cortes guardados (${snapshots.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppInsets.md),
        ],
        if (snapshots.isEmpty)
          GenericEmptyState(
            icon: Icons.history_rounded,
            title: 'Sin cortes guardados',
            subtitle: 'Realiza un corte en "Por producto" o "Por categoría" para consultar aquí su historial de fechas, diferencias y notas.',
            actionLabel: canCreateSnapshot ? 'Hacer corte' : null,
            onAction: canCreateSnapshot ? onOpenCategoryReconciliation : null,
          )
        else if (context.isCompact)
          for (final snap in snapshots) ...[
            _buildMobileCard(context, snap, custom),
            const SizedBox(height: AppInsets.sm),
          ]
        else
          AppDataTableCard(
            columns: const [
              DataColumn(label: Text('Fecha')),
              DataColumn(label: Text('Tipo')),
              DataColumn(label: Text('Producto / Categoría')),
              DataColumn(label: Text('Alcance')),
              DataColumn(label: Text('Sistema'), numeric: true),
              DataColumn(label: Text('Conteo manual'), numeric: true),
              DataColumn(label: Text('Diferencia')),
              DataColumn(label: Text('Nota')),
            ],
            rows: snapshots
                .map((snap) => _buildRow(context, snap, custom))
                .toList(growable: false),
          ),
      ],
    );

    if (embedded) return content;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        context.pageTopPadding,
        context.pagePadding,
        0,
      ),
      child: content,
    );
  }

  DataRow _buildRow(
    BuildContext context,
    ReconciliationSnapshot snap,
    AppCustomColors custom,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final allow = snap.allowDecimals;
    final unit = snap.baseUnit;
    final diff = snap.difference;
    final diffColor = diff.isZero
        ? custom.feedbackSuccess
        : (diff.isNegative ? custom.feedbackError : custom.feedbackWarning);
    final diffText = _formatDifference(diff, unit, allow);

    return DataRow(
      cells: [
        DataCell(
          Text(
            Formatters.formatDateTime(snap.createdAt),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        DataCell(
          Text(
            snap.isProductCut ? 'Producto' : 'Categoría',
            style: theme.textTheme.labelMedium?.copyWith(
              color: snap.isProductCut ? colors.primary : colors.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DataCell(
          Text(
            snap.scopeLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        DataCell(Text(snap.countTarget.label)),
        DataCell(
          Text('${snap.expectedForTarget.format(allowDecimals: allow)} $unit'),
        ),
        DataCell(
          Text(
            '${snap.manualCount.format(allowDecimals: allow)} $unit',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DataCell(
          Text(
            diffText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: diffColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(
              snap.note?.isNotEmpty == true ? snap.note! : '—',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileCard(
    BuildContext context,
    ReconciliationSnapshot snap,
    AppCustomColors custom,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final allow = snap.allowDecimals;
    final unit = snap.baseUnit;
    final diff = snap.difference;
    final diffColor = diff.isZero
        ? custom.feedbackSuccess
        : (diff.isNegative ? custom.feedbackError : custom.feedbackWarning);
    final diffText = _formatDifference(diff, unit, allow);
    final typeLabel = snap.isProductCut ? 'Producto' : 'Categoría';
    final dateLabel = Formatters.formatDateTime(snap.createdAt);

    return AppDataListCard(
      onTap: () => openReportDetailPage(
        context,
        title: snap.scopeLabel,
        subtitle: '$typeLabel · ${snap.countTarget.label} · $dateLabel',
        highlightLabel: 'Diferencia',
        highlightValue: diffText,
        entries: [
          ReportDetailEntry(label: 'Tipo', value: typeLabel),
          ReportDetailEntry(label: 'Alcance', value: snap.countTarget.label),
          ReportDetailEntry(
            label: 'Bodega (sistema)',
            value:
                '${snap.expectedWarehouse.format(allowDecimals: allow)} $unit',
          ),
          ReportDetailEntry(
            label: 'Venta (sistema)',
            value: '${snap.expectedSales.format(allowDecimals: allow)} $unit',
          ),
          ReportDetailEntry(
            label: 'Esperado (${snap.countTarget.label.toLowerCase()})',
            value:
                '${snap.expectedForTarget.format(allowDecimals: allow)} $unit',
          ),
          ReportDetailEntry(
            label: 'Conteo manual',
            value: '${snap.manualCount.format(allowDecimals: allow)} $unit',
          ),
          if (snap.note != null && snap.note!.isNotEmpty)
            ReportDetailEntry(label: 'Descripción', value: snap.note!),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  snap.scopeLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppInsets.xs),
                Text(
                  '$typeLabel · ${snap.countTarget.label} · $dateLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppInsets.sm),
          Text(
            diffText,
            style: theme.textTheme.labelLarge?.copyWith(
              color: diffColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDifference(Quantity diff, String unit, bool allow) {
    if (diff.isZero) return 'Cuadra exacto';
    if (diff.isNegative) {
      return 'Falta ${Quantity(-diff.value).format(allowDecimals: allow)} $unit';
    }
    return 'Sobra ${diff.format(allowDecimals: allow)} $unit';
  }
}
