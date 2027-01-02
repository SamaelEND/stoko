import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/value_objects/quantity.dart';

/// Alcance al exportar cortes ya registrados (CSV o PDF).
enum CutsExportScope { byProduct, byCategory, both }

/// Modal adaptativo (BottomSheet en móvil, Dialog en escritorio) para elegir
/// qué cortes registrados exportar: por producto, por categoría o ambos.
Future<CutsExportScope?> showCutsExportModal({
  required BuildContext context,
  required String formatLabel,
  required IconData confirmIcon,
  required int productCutsCount,
  required int categoryCutsCount,
}) {
  final hasProducts = productCutsCount > 0;
  final hasCategories = categoryCutsCount > 0;
  var selected = (hasProducts && hasCategories)
      ? CutsExportScope.both
      : hasProducts
      ? CutsExportScope.byProduct
      : CutsExportScope.byCategory;

  return showAppBottomSheet<CutsExportScope>(
    context: context,
    builder: (modalContext) => StatefulBuilder(
      builder: (context, setState) {
        return AppModalLayout(
          title: 'Exportar cortes ($formatLabel)',
          confirmText: 'Exportar $formatLabel',
          confirmIcon: confirmIcon,
          onCancel: () => Navigator.of(modalContext).pop(),
          onConfirm: () => Navigator.of(modalContext).pop(selected),
          content: RadioGroup<CutsExportScope>(
            groupValue: selected,
            onChanged: (value) {
              if (value != null) setState(() => selected = value);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<CutsExportScope>(
                  value: CutsExportScope.byProduct,
                  enabled: hasProducts,
                  title: const Text('Cortes por producto'),
                  subtitle: Text(
                    hasProducts
                        ? '$productCutsCount ${productCutsCount == 1 ? 'corte guardado' : 'cortes guardados'}'
                        : 'Sin cortes por producto',
                  ),
                ),
                RadioListTile<CutsExportScope>(
                  value: CutsExportScope.byCategory,
                  enabled: hasCategories,
                  title: const Text('Cortes por categoría'),
                  subtitle: Text(
                    hasCategories
                        ? '$categoryCutsCount ${categoryCutsCount == 1 ? 'corte guardado' : 'cortes guardados'}'
                        : 'Sin cortes por categoría',
                  ),
                ),
                RadioListTile<CutsExportScope>(
                  value: CutsExportScope.both,
                  enabled: hasProducts && hasCategories,
                  title: const Text('Ambos (producto y categoría)'),
                  subtitle: const Text(
                    'Incluye cada tipo en su propia sección / tabla',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Resumen compacto en Wrap con Bodega, Venta y Total del sistema.
class CutStockSummaryWrap extends StatelessWidget {
  const CutStockSummaryWrap({
    super.key,
    required this.warehouse,
    required this.sales,
    required this.unit,
    required this.allowDecimals,
  });

  final Quantity warehouse;
  final Quantity sales;
  final String unit;
  final bool allowDecimals;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: AppInsets.md,
      runSpacing: AppInsets.xs,
      children: [
        Text(
          'Bodega: ${warehouse.format(allowDecimals: allowDecimals)} $unit',
          style: text.bodySmall,
        ),
        Text(
          'Venta: ${sales.format(allowDecimals: allowDecimals)} $unit',
          style: text.bodySmall,
        ),
        Text(
          'Total: ${(warehouse + sales).format(allowDecimals: allowDecimals)} $unit',
          style: text.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),
      ],
    );
  }
}

/// Métrica compacta de existencias en sistema mostrada en el modal de corte.
class CutSystemMetric extends StatelessWidget {
  const CutSystemMetric({
    super.key,
    required this.label,
    required this.value,
    required this.highlighted,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final color = highlighted ? colors.primary : colors.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: text.labelSmall?.copyWith(
            color: color,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: text.titleMedium?.copyWith(
            color: highlighted ? colors.primary : colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Indicador visual de cuadre exacto, faltante o sobrante en el modal de corte.
class CutDifferencePill extends StatelessWidget {
  const CutDifferencePill({
    super.key,
    required this.difference,
    required this.unit,
    required this.allowDecimals,
  });

  final Quantity difference;
  final String unit;
  final bool allowDecimals;

  @override
  Widget build(BuildContext context) {
    final custom = context.customColors;
    final isExact = difference.isZero;
    final isMissing = difference.isNegative;
    final color = isExact
        ? custom.feedbackSuccess
        : (isMissing ? custom.feedbackError : custom.feedbackWarning);
    final label = isExact
        ? 'Cuadra exacto'
        : isMissing
        ? 'Faltan ${Quantity(-difference.value).format(allowDecimals: allowDecimals)} $unit'
        : 'Sobran ${difference.format(allowDecimals: allowDecimals)} $unit';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.md,
        vertical: AppInsets.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Row(
        children: [
          Icon(
            isExact ? Icons.check_circle_outline : Icons.warning_amber_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: AppInsets.sm),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
