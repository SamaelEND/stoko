import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../domain/entities/reconciliation_row.dart';
import '../../../domain/entities/reconciliation_snapshot.dart';
import 'cuts_export_modal.dart';

/// Abre el modal adaptativo (BottomSheet en móvil, Dialog en escritorio) para
/// registrar un corte de auditoría de un **producto** sin modificar el stock.
Future<bool?> showProductCutModal({
  required BuildContext context,
  required String servicePointId,
  required ReconciliationRow row,
  required Future<String?> Function(CreateReconciliationSnapshotParams params)
  onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _CutAuditModal(
      title: 'Hacer corte · Producto',
      subtitle: row.product.sku.isNotEmpty
          ? '${row.product.sku} · ${row.product.name}'
          : row.product.name,
      servicePointId: servicePointId,
      categoryId: row.product.categoryId,
      productId: row.product.id,
      scopeBaseName: row.product.name,
      rowsByUnit: {
        row.product.baseUnit: [row],
      },
      onSave: onSave,
    ),
  );
}

/// Abre el modal adaptativo para registrar un corte de auditoría de una **categoría**
/// sin modificar el stock. Si la categoría tiene unidades mixtas, permite elegir la
/// unidad a contar y muestra aviso claro de los productos excluidos.
Future<bool?> showCategoryCutModal({
  required BuildContext context,
  required String servicePointId,
  required Category category,
  required List<ReconciliationRow> categoryRows,
  required Future<String?> Function(CreateReconciliationSnapshotParams params)
  onSave,
}) {
  final grouped = <String, List<ReconciliationRow>>{};
  for (final row in categoryRows) {
    grouped.putIfAbsent(row.product.baseUnit, () => []).add(row);
  }
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _CutAuditModal(
      title: 'Hacer corte · Categoría',
      subtitle: category.name,
      servicePointId: servicePointId,
      categoryId: category.id,
      productId: null,
      scopeBaseName: category.name,
      rowsByUnit: grouped,
      onSave: onSave,
    ),
  );
}

class _CutAuditModal extends StatefulWidget {
  const _CutAuditModal({
    required this.title,
    required this.subtitle,
    required this.servicePointId,
    required this.categoryId,
    required this.productId,
    required this.scopeBaseName,
    required this.rowsByUnit,
    required this.onSave,
  });

  final String title;
  final String subtitle;
  final String servicePointId;
  final String? categoryId;
  final String? productId;
  final String scopeBaseName;
  final Map<String, List<ReconciliationRow>> rowsByUnit;
  final Future<String?> Function(CreateReconciliationSnapshotParams params)
  onSave;

  @override
  State<_CutAuditModal> createState() => _CutAuditModalState();
}

class _CutAuditModalState extends State<_CutAuditModal> {
  final _manualController = TextEditingController();
  final _noteController = TextEditingController();
  late String _selectedUnit = widget.rowsByUnit.keys.first;
  ReconciliationCountTarget _target = ReconciliationCountTarget.total;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _manualController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<ReconciliationRow> get _activeRows =>
      widget.rowsByUnit[_selectedUnit] ?? const [];

  bool get _allowDecimals => _activeRows.any((r) => r.product.allowDecimals);

  bool get _hasMixedUnits => widget.rowsByUnit.length > 1;

  ({
    Quantity entries,
    Quantity sales,
    Quantity otherOut,
    Quantity warehouse,
    Quantity salesStock,
    Quantity total,
  })
  get _totals {
    var entries = Quantity.zero,
        sales = Quantity.zero,
        otherOut = Quantity.zero,
        warehouse = Quantity.zero,
        salesStock = Quantity.zero;
    for (final row in _activeRows) {
      entries = entries + row.initialStock + row.purchases;
      sales = sales + row.sales;
      otherOut = otherOut + row.internalUse + row.waste;
      warehouse = warehouse + row.actualWarehouse;
      salesStock = salesStock + row.actualSales;
    }
    return (
      entries: entries,
      sales: sales,
      otherOut: otherOut,
      warehouse: warehouse,
      salesStock: salesStock,
      total: warehouse + salesStock,
    );
  }

  Quantity get _expectedForTarget {
    final t = _totals;
    return switch (_target) {
      ReconciliationCountTarget.total => t.total,
      ReconciliationCountTarget.warehouse => t.warehouse,
      ReconciliationCountTarget.sales => t.salesStock,
    };
  }

  Quantity? get _parsedManual {
    final raw = _manualController.text.trim();
    if (raw.isEmpty) return null;
    try {
      return Quantity.parse(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final manual = _parsedManual;
    if (manual == null || manual.isNegative) {
      setState(() => _errorMessage = 'Ingresa un conteo manual válido (≥ 0).');
      return;
    }
    final diff = manual - _expectedForTarget;
    final trimmedNote = _noteController.text.trim();
    if (!diff.isZero && trimmedNote.isEmpty) {
      setState(
        () => _errorMessage = 'Hay una diferencia en el conteo. Agrega una descripción obligatoria.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final totals = _totals;
    final scopeLabel = _hasMixedUnits
        ? '${widget.scopeBaseName} ($_selectedUnit)'
        : widget.scopeBaseName;

    final error = await widget.onSave(
      CreateReconciliationSnapshotParams(
        servicePointId: widget.servicePointId,
        categoryId: widget.categoryId,
        productId: widget.productId,
        countTarget: _target,
        scopeLabel: scopeLabel,
        baseUnit: _selectedUnit,
        allowDecimals: _allowDecimals,
        entries: totals.entries,
        sales: totals.sales,
        otherOut: totals.otherOut,
        expectedWarehouse: totals.warehouse,
        expectedSales: totals.salesStock,
        manualCount: manual,
        note: trimmedNote.isEmpty ? null : trimmedNote,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final totals = _totals;
    final allow = _allowDecimals;
    final manual = _parsedManual;
    final diff = manual == null ? null : manual - _expectedForTarget;
    final requiresNote = diff != null && !diff.isZero;

    final excludedUnits = widget.rowsByUnit.entries
        .where((e) => e.key != _selectedUnit)
        .toList(growable: false);
    final excludedCount = excludedUnits.fold<int>(
      0,
      (acc, e) => acc + e.value.length,
    );

    return AppModalLayout(
      title: widget.title,
      subtitle: widget.subtitle,
      errorMessage: _errorMessage,
      confirmText: 'Guardar corte',
      confirmIcon: Icons.fact_check_rounded,
      isSubmitting: _isSubmitting,
      onConfirm: _submit,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_hasMixedUnits) ...[
            const AppFilterSectionLabel(label: 'UNIDAD A CONTAR'),
            const SizedBox(height: AppInsets.xs),
            Wrap(
              spacing: AppInsets.sm,
              runSpacing: AppInsets.xs,
              children: [
                for (final entry in widget.rowsByUnit.entries)
                  ChoiceChip(
                    label: Text('${entry.key} (${entry.value.length})'),
                    selected: _selectedUnit == entry.key,
                    onSelected: (_) => setState(() {
                      _selectedUnit = entry.key;
                      _errorMessage = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppInsets.sm),
            Container(
              padding: const EdgeInsets.all(AppInsets.sm),
              decoration: BoxDecoration(
                color: custom.feedbackWarning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.field),
                border: Border.all(
                  color: custom.feedbackWarning.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: custom.feedbackWarning,
                  ),
                  const SizedBox(width: AppInsets.sm),
                  Expanded(
                    child: Text(
                      'Se cuentan ${_activeRows.length} productos en $_selectedUnit. '
                      'No se incluyen $excludedCount productos en otras unidades '
                      '(${excludedUnits.map((e) => e.key).join(', ')}).',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppInsets.md),
          ],
          // Bloque superior: existencias reales del sistema (solo lectura).
          Container(
            padding: const EdgeInsets.all(AppInsets.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadii.field),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXISTENCIAS EN SISTEMA',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: AppInsets.sm),
                Wrap(
                  spacing: AppInsets.lg,
                  runSpacing: AppInsets.sm,
                  children: [
                    CutSystemMetric(
                      label: 'Bodega',
                      value:
                          '${totals.warehouse.format(allowDecimals: allow)} $_selectedUnit',
                      highlighted:
                          _target == ReconciliationCountTarget.warehouse,
                    ),
                    CutSystemMetric(
                      label: 'Venta',
                      value:
                          '${totals.salesStock.format(allowDecimals: allow)} $_selectedUnit',
                      highlighted: _target == ReconciliationCountTarget.sales,
                    ),
                    CutSystemMetric(
                      label: 'Total',
                      value:
                          '${totals.total.format(allowDecimals: allow)} $_selectedUnit',
                      highlighted: _target == ReconciliationCountTarget.total,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppInsets.md),
          const AppFilterSectionLabel(label: 'ALCANCE DEL CONTEO MANUAL'),
          const SizedBox(height: AppInsets.xs),
          AppFilterSegmentedBar<ReconciliationCountTarget>(
            selected: _target,
            options: const [
              (ReconciliationCountTarget.total, 'Total'),
              (ReconciliationCountTarget.warehouse, 'Solo Bodega'),
              (ReconciliationCountTarget.sales, 'Solo Venta'),
            ],
            onChanged: (next) => setState(() {
              _target = next;
              _errorMessage = null;
            }),
          ),
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _manualController,
            keyboardType: TextInputType.numberWithOptions(decimal: allow),
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => _errorMessage = null),
            decoration: InputDecoration(
              labelText:
                  'Conteo manual (${_target.label.toLowerCase()}) en $_selectedUnit',
              hintText:
                  'Sistema: ${_expectedForTarget.format(allowDecimals: allow)}',
            ),
          ),
          if (diff != null) ...[
            const SizedBox(height: AppInsets.sm),
            CutDifferencePill(
              difference: diff,
              unit: _selectedUnit,
              allowDecimals: allow,
            ),
          ],
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            maxLength: 200,
            onChanged: (_) => setState(() => _errorMessage = null),
            decoration: InputDecoration(
              labelText: requiresNote
                  ? 'Descripción / motivo (obligatorio)'
                  : 'Descripción / nota (opcional)',
              hintText: requiresNote
                  ? 'Explica qué pasó con la diferencia encontrada...'
                  : 'Ej. Corte semanal sin novedad',
            ),
          ),
          Text(
            'Este corte guarda únicamente el registro de auditoría y no modifica el stock.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
