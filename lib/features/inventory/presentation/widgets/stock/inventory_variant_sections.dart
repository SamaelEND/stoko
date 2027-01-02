import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../domain/entities/product_variant.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/entities/movement_type.dart';

/// Tarjeta con switch para activar o desactivar el control de existencias por variante.
class TrackByVariantCard extends StatelessWidget {
  const TrackByVariantCard({
    super.key,
    required this.enabled,
    required this.isBusy,
    required this.onChanged,
  });

  final bool enabled;
  final bool isBusy;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bgColor = enabled ? null : colors.tertiaryContainer;
    final fgColor = enabled ? null : colors.onTertiaryContainer;

    return Card.outlined(
      color: bgColor,
      child: SwitchListTile.adaptive(
        value: enabled,
        onChanged: isBusy ? null : onChanged,
        title: Text(
          'Existencias por variante',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: fgColor,
          ),
        ),
        subtitle: Text(
          enabled ? 'Cada variante lleva su propio saldo en Bodega y Venta.' : 'Desactivado: el stock se lleva solo en General. Actívalo para operar por variante.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: fgColor ?? colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Fila de desglose de existencias de una variante dentro de `InventoryDetailSheet`.
class VariantStockTile extends StatelessWidget {
  const VariantStockTile({
    super.key,
    required this.variant,
    required this.balance,
    required this.allowDecimals,
    required this.baseUnit,
    required this.canOperate,
    required this.canAllocate,
    required this.onAllocate,
    required this.onQuickMovement,
  });

  final ProductVariant variant;
  final VariantStockBalance? balance;
  final bool allowDecimals;
  final String baseUnit;
  final bool canOperate;
  final bool canAllocate;
  final VoidCallback onAllocate;
  final ValueChanged<MovementType> onQuickMovement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final w = balance?.warehouseStock ?? Quantity.zero;
    final s = balance?.salesStock ?? Quantity.zero;

    return Padding(
      padding: const EdgeInsets.all(AppInsets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      variant.label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      variant.sku,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (canAllocate)
                IconButton(
                  tooltip: 'Repartir desde general a ${variant.label}',
                  icon: Icon(Icons.call_split_rounded, color: colors.primary),
                  onPressed: onAllocate,
                ),
            ],
          ),
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.md,
            runSpacing: AppInsets.xs,
            children: [
              Text(
                'Bodega: ${w.format(allowDecimals: allowDecimals)} $baseUnit',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: w.isPositive
                      ? custom.feedbackInfo
                      : colors.onSurfaceVariant,
                ),
              ),
              Text(
                'Venta: ${s.format(allowDecimals: allowDecimals)} $baseUnit',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: s.isPositive
                      ? custom.feedbackSuccess
                      : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (canOperate) ...[
            const SizedBox(height: AppInsets.sm),
            Wrap(
              spacing: AppInsets.xs,
              runSpacing: AppInsets.xs,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.swap_horiz_rounded, size: 16),
                  label: const Text('Surtir'),
                  onPressed: () =>
                      onQuickMovement(MovementType.transferToSales),
                ),
                ActionChip(
                  avatar: const Icon(Icons.keyboard_return_rounded, size: 16),
                  label: const Text('A Bodega'),
                  onPressed: () =>
                      onQuickMovement(MovementType.returnToWarehouse),
                ),
                ActionChip(
                  avatar: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                  label: const Text('Comprar'),
                  onPressed: () => onQuickMovement(MovementType.purchase),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Selectores de variante destino y origen de surtido usados en `MovementBottomSheet`.
class MovementVariantSelectors extends StatelessWidget {
  const MovementVariantSelectors({
    super.key,
    required this.variants,
    required this.selectedVariant,
    required this.isSubmitting,
    required this.canSourceFromGeneral,
    required this.sourceFromGeneralWarehouse,
    required this.variantWarehouseText,
    required this.generalWarehouseText,
    required this.onSelectVariant,
    required this.onSelectSourceFromGeneral,
  });

  final List<ProductVariant> variants;
  final ProductVariant? selectedVariant;
  final bool isSubmitting;
  final bool canSourceFromGeneral;
  final bool sourceFromGeneralWarehouse;
  final String variantWarehouseText;
  final String generalWarehouseText;
  final ValueChanged<ProductVariant?> onSelectVariant;
  final ValueChanged<bool> onSelectSourceFromGeneral;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: colors.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (variants.isNotEmpty) ...[
          Text('Destino / Variante', style: labelStyle),
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.sm,
            runSpacing: AppInsets.xs,
            children: [
              ChoiceChip(
                label: const Text('General'),
                selected: selectedVariant == null,
                onSelected: isSubmitting ? null : (_) => onSelectVariant(null),
              ),
              for (final variant in variants)
                ChoiceChip(
                  label: Text(variant.label),
                  selected: selectedVariant?.id == variant.id,
                  onSelected: isSubmitting
                      ? null
                      : (_) => onSelectVariant(variant),
                ),
            ],
          ),
          const SizedBox(height: AppInsets.md),
        ],
        if (canSourceFromGeneral && selectedVariant != null) ...[
          Text('Origen del surtido', style: labelStyle),
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.sm,
            runSpacing: AppInsets.xs,
            children: [
              ChoiceChip(
                label: Text(
                  'Bodega ${selectedVariant!.label} ($variantWarehouseText)',
                ),
                selected: !sourceFromGeneralWarehouse,
                onSelected: isSubmitting
                    ? null
                    : (_) => onSelectSourceFromGeneral(false),
              ),
              ChoiceChip(
                label: Text('Bodega General ($generalWarehouseText)'),
                selected: sourceFromGeneralWarehouse,
                onSelected: isSubmitting
                    ? null
                    : (_) => onSelectSourceFromGeneral(true),
              ),
            ],
          ),
          const SizedBox(height: AppInsets.md),
        ],
      ],
    );
  }
}
