import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../domain/entities/sale_cart_line.dart';

/// Tarjeta individual de una línea del carrito: inicial, nombre y precio
/// arriba con eliminar; subtotal abajo a la izquierda y stepper a la derecha.
class SaleCartLineTile extends StatelessWidget {
  const SaleCartLineTile({
    super.key,
    required this.line,
    required this.enabled,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final SaleCartLine line;
  final bool enabled;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = line.product;
    final quantityText = line.quantity.format(
      allowDecimals: product.allowDecimals,
    );
    final canDecrement =
        enabled && (line.quantity - Quantity.fromInt(1)).isPositive;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductInitialAvatar(name: product.name),
                const SizedBox(width: AppInsets.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (line.variantDisplayLabel != null) ...[
                        const SizedBox(height: 1),
                        Text(
                          line.variantDisplayLabel!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 1),
                      Text(
                        '${Formatters.formatMoney(line.unitPrice)} / ${product.baseUnit}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Quitar del carrito',
                  onPressed: enabled ? onRemove : null,
                  icon: const Icon(Icons.delete_outline_rounded),
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  color: colors.error,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppInsets.xs + 2,
                    runSpacing: AppInsets.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Subtotal',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        Formatters.formatMoney(line.subtotal),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppInsets.sm),
                _QuantityStepper(
                  quantityText: '$quantityText ${product.baseUnit}',
                  canDecrement: canDecrement,
                  enabled: enabled,
                  onDecrement: onDecrement,
                  onIncrement: onIncrement,
                ),
              ],
            ),
            if (line.usesWarehouseStock) ...[
              const SizedBox(height: AppInsets.sm),
              Text(
                'Tomará ${line.warehouseShortfall.format(allowDecimals: product.allowDecimals)} '
                '${product.baseUnit} desde Bodega al confirmar.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.tertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (line.usesGeneralStock) ...[
              const SizedBox(height: AppInsets.sm),
              Text(
                'Tomará ${line.generalShortfall.format(allowDecimals: product.allowDecimals)} '
                '${product.baseUnit} desde stock General al confirmar.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.tertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (line.hasInsufficientStock) ...[
              const SizedBox(height: AppInsets.sm),
              Text(
                'Stock insuficiente (Venta: '
                '${line.availableStock.format(allowDecimals: product.allowDecimals)}, '
                'Bodega: ${line.warehouseStock.format(allowDecimals: product.allowDecimals)} '
                '${product.baseUnit}).',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantityText,
    required this.canDecrement,
    required this.enabled,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String quantityText;
  final bool canDecrement;
  final bool enabled;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Disminuir cantidad',
            onPressed: canDecrement ? onDecrement : null,
            icon: const Icon(Icons.remove_rounded),
            iconSize: 16,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 28, maxWidth: 72),
            child: Text(
              quantityText,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            tooltip: 'Aumentar cantidad',
            onPressed: enabled ? onIncrement : null,
            icon: const Icon(Icons.add_rounded),
            iconSize: 16,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductInitialAvatar extends StatelessWidget {
  const _ProductInitialAvatar({required this.name});

  final String name;

  String get _initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Text(
          _initial,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
          maxLines: 1,
        ),
      ),
    );
  }
}
