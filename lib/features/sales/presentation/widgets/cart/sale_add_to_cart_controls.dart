import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../domain/entities/sale_cart_line.dart';

/// Fila de control de cantidad con stepper `- [ 1 ] +` y subtítulo contextual.
class SaleQuantityControlRow extends StatelessWidget {
  const SaleQuantityControlRow({
    super.key,
    required this.unit,
    required this.allowDecimals,
    required this.controller,
    required this.subtitle,
    this.subtitleColor,
    this.autofocus = false,
    required this.onStep,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String unit;
  final bool allowDecimals;
  final TextEditingController controller;
  final String subtitle;
  final Color? subtitleColor;
  final bool autofocus;
  final ValueChanged<int> onStep;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppInsets.md,
      runSpacing: AppInsets.sm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Cantidad ($unit)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: subtitleColor ?? colors.onSurfaceVariant,
                fontWeight: subtitleColor != null ? FontWeight.w700 : null,
              ),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.field),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Disminuir cantidad',
                onPressed: () => onStep(-1),
                icon: const Icon(Icons.remove_rounded, size: 18),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
              SizedBox(
                width: 64,
                child: TextField(
                  controller: controller,
                  autofocus: autofocus,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: allowDecimals,
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: AppInsets.sm,
                    ),
                  ),
                  onChanged: onChanged,
                  onSubmitted: (_) => onSubmitted(),
                ),
              ),
              IconButton(
                tooltip: 'Aumentar cantidad',
                onPressed: () => onStep(1),
                icon: const Icon(Icons.add_rounded, size: 18),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tarjeta de resumen de la selección actual y su subtotal (columna derecha en escritorio).
class SaleSelectionSummaryCard extends StatelessWidget {
  const SaleSelectionSummaryCard({
    super.key,
    required this.summaryLabel,
    required this.subtotal,
  });

  final String summaryLabel;
  final Money? subtotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppInsets.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Resumen de selección',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          Text(
            summaryLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Divider(height: AppInsets.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Subtotal',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                subtotal != null ? Formatters.formatMoney(subtotal!) : '—',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Lista compacta de chips de líneas ya agregadas al carrito para este producto.
class SaleProductCartChips extends StatelessWidget {
  const SaleProductCartChips({
    super.key,
    required this.productName,
    required this.lines,
    required this.allowDecimals,
    required this.horizontalScroll,
    required this.onRemoveLine,
  });

  final String productName;
  final List<SaleCartLine> lines;
  final bool allowDecimals;
  final bool horizontalScroll;
  final ValueChanged<String> onRemoveLine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final chips = [
      for (final line in lines)
        InputChip(
          visualDensity: VisualDensity.compact,
          label: Text(
            '${line.quantity.format(allowDecimals: allowDecimals)}× '
            '${line.variantDisplayLabel ?? productName}',
          ),
          onDeleted: () => onRemoveLine(line.lineKey),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'En carrito de $productName',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${lines.length} ${lines.length == 1 ? 'selección' : 'selecciones'}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppInsets.xs),
        if (horizontalScroll)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < chips.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppInsets.xs),
                  chips[i],
                ],
              ],
            ),
          )
        else
          Wrap(
            spacing: AppInsets.xs,
            runSpacing: AppInsets.xs,
            children: chips,
          ),
      ],
    );
  }
}
