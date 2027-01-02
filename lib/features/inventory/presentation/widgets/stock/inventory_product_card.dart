import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/entities/movement_type.dart';

/// Tarjeta operativa por producto mostrando Bodega, Venta, badge compacto de
/// variantes y acciones rápidas. Al tocar la tarjeta se abre el detalle completo.
class InventoryProductCard extends StatelessWidget {
  const InventoryProductCard({
    super.key,
    required this.item,
    required this.canOperate,
    required this.isBusy,
    required this.onQuickMovement,
    this.onTap,
    this.onAllocateToVariant,
  });

  final InventoryItem item;
  final bool canOperate;
  final bool isBusy;
  final ValueChanged<MovementType> onQuickMovement;
  final VoidCallback? onTap;
  final VoidCallback? onAllocateToVariant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final product = item.product;

    final warehouseText =
        '${item.warehouseStock.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}';
    final salesText =
        '${item.salesStock.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}';
    final warehousePkg = item.formatPackageEquivalent(item.warehouseStock);
    final salesPkg = item.formatPackageEquivalent(item.salesStock);

    final activeVariantsCount = product.activeVariants.length;
    final packagesCount = product.effectivePackages.length;

    return AppDataListCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.md,
        vertical: AppInsets.sm,
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppInsets.xs + 2,
                      runSpacing: AppInsets.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          product.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (activeVariantsCount > 0)
                          _MetaChip(
                            label:
                                '$activeVariantsCount ${activeVariantsCount == 1 ? 'variante' : 'variantes'}',
                            background: colors.primaryContainer,
                            foreground: colors.onPrimaryContainer,
                          ),
                        if (packagesCount > 0)
                          _MetaChip(
                            label:
                                '$packagesCount ${packagesCount == 1 ? 'presentación' : 'presentaciones'}',
                            background: colors.secondaryContainer,
                            foreground: colors.onSecondaryContainer,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (product.sku.isNotEmpty) product.sku,
                        item.categoryName,
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (canOperate)
                AppActionPopover(
                  headerLabel: 'Movimientos',
                  actions: [
                    if (onAllocateToVariant != null &&
                        product.hasActiveVariants &&
                        item.effectiveBaseTotalStock.isPositive)
                      AppPopoverAction(
                        icon: Icons.call_split_rounded,
                        title: 'Repartir a variante',
                        onTap: isBusy ? null : onAllocateToVariant,
                      ),
                    AppPopoverAction(
                      icon: Icons.keyboard_return_rounded,
                      title: 'Devolver a Bodega',
                      onTap: isBusy
                          ? null
                          : () =>
                                onQuickMovement(MovementType.returnToWarehouse),
                    ),
                    AppPopoverAction(
                      icon: Icons.person_outline_rounded,
                      title: 'Uso interno',
                      onTap: isBusy
                          ? null
                          : () => onQuickMovement(MovementType.internalUse),
                    ),
                    AppPopoverAction(
                      icon: Icons.delete_outline_rounded,
                      title: 'Merma',
                      isDestructive: true,
                      onTap: isBusy
                          ? null
                          : () => onQuickMovement(MovementType.waste),
                    ),
                    AppPopoverAction(
                      icon: Icons.tune_rounded,
                      title: 'Ajuste manual',
                      onTap: isBusy
                          ? null
                          : () => onQuickMovement(MovementType.adjustment),
                    ),
                  ],
                  triggerBuilder: (context, controller) => IconButton(
                    tooltip: 'Más movimientos',
                    icon: const Icon(Icons.more_vert_rounded, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 34,
                    ),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: isBusy
                        ? null
                        : () => controller.isOpen
                              ? controller.close()
                              : controller.open(),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _StockZoneBox(
                  label: 'Bodega',
                  value: warehouseText,
                  packageEquivalent: warehousePkg,
                  accentColor: custom.feedbackInfo,
                  backgroundColor: colors.surfaceContainerLow,
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              Expanded(
                child: _StockZoneBox(
                  label: 'Venta',
                  value: salesText,
                  packageEquivalent: salesPkg,
                  accentColor: custom.feedbackSuccess,
                  backgroundColor: colors.surfaceContainerLow,
                ),
              ),
            ],
          ),
          if (canOperate) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.md,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: isBusy
                        ? null
                        : () => onQuickMovement(MovementType.purchase),
                    child: const Text('Comprar'),
                  ),
                ),
                const SizedBox(width: AppInsets.sm),
                Expanded(
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.md,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: isBusy
                        ? null
                        : () => onQuickMovement(MovementType.transferToSales),
                    child: const Text('Surtir'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _StockZoneBox extends StatelessWidget {
  const _StockZoneBox({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.backgroundColor,
    this.packageEquivalent,
  });

  final String label;
  final String value;
  final String? packageEquivalent;
  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.field),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppInsets.xs),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (packageEquivalent != null) ...[
            const SizedBox(height: 1),
            Text(
              packageEquivalent!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
