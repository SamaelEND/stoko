import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement_type.dart';

/// Tarjeta operativa por producto mostrando Bodega, Venta, equivalente en empaques y acciones rápidas.
/// Las ventas se registran exclusivamente desde la sección dedicada de Ventas.
class InventoryProductCard extends StatelessWidget {
  const InventoryProductCard({
    super.key,
    required this.item,
    required this.canOperate,
    required this.isBusy,
    required this.onQuickMovement,
    required this.onPhysicalCount,
  });

  final InventoryItem item;
  final bool canOperate;
  final bool isBusy;
  final ValueChanged<MovementType> onQuickMovement;
  final VoidCallback onPhysicalCount;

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

    return AppDataListCard(
      padding: const EdgeInsets.all(AppInsets.md),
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
                    Text(
                      product.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppInsets.xs),
                    Text(
                      [
                        if (product.sku.isNotEmpty) product.sku,
                        item.categoryName,
                        if (product.hasPackage)
                          product.effectivePackages
                              .map(
                                (p) => p.formatLabel(
                                  baseUnit: product.baseUnit,
                                  allowDecimals: product.allowDecimals,
                                ),
                              )
                              .join(' / '),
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
                      icon: Icons.fact_check_outlined,
                      title: 'Conteo físico',
                      onTap: isBusy ? null : onPhysicalCount,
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
                    icon: const Icon(Icons.more_vert_rounded),
                    onPressed: isBusy
                        ? null
                        : () => controller.isOpen
                              ? controller.close()
                              : controller.open(),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppInsets.sm),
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
            const SizedBox(height: AppInsets.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isBusy
                        ? null
                        : () => onQuickMovement(MovementType.purchase),
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: const Text('Comprar'),
                  ),
                ),
                const SizedBox(width: AppInsets.sm),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: isBusy
                        ? null
                        : () => onQuickMovement(MovementType.transferToSales),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: const Text('Surtir'),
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
      padding: const EdgeInsets.all(AppInsets.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.field),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (packageEquivalent != null) ...[
            const SizedBox(height: 2),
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
