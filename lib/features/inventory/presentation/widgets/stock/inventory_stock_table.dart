import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/entities/movement_type.dart';

/// Tabla operativa de escritorio/tablet para Existencias por Punto de Servicio.
/// Al seleccionar una fila se abre el detalle completo con desglose por variantes.
class InventoryStockTable extends StatelessWidget {
  const InventoryStockTable({
    super.key,
    required this.items,
    required this.canOperate,
    required this.isBusy,
    required this.onQuickMovement,
    this.onSelectItem,
    this.onAllocateToVariant,
  });

  final List<InventoryItem> items;
  final bool canOperate;
  final bool isBusy;
  final void Function(InventoryItem item, MovementType type) onQuickMovement;
  final ValueChanged<InventoryItem>? onSelectItem;
  final ValueChanged<InventoryItem>? onAllocateToVariant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final nameStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    Widget capped(double maxWidth, Widget child) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );

    Widget stockCell({
      required String value,
      required String? packageEquivalent,
      required Color accentColor,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppInsets.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
            if (packageEquivalent != null)
              Text(
                packageEquivalent,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      );
    }

    return AppDataTableCard(
      columns: [
        const DataColumn(label: Text('SKU')),
        const DataColumn(label: Text('Producto')),
        const DataColumn(label: Text('Categoría')),
        const DataColumn(label: Text('Bodega'), numeric: true),
        const DataColumn(label: Text('Venta'), numeric: true),
        const DataColumn(label: Text('Total'), numeric: true),
        if (canOperate) const DataColumn(label: Text('Acciones')),
      ],
      rows: items
          .map((item) {
            final product = item.product;
            final allow = product.allowDecimals;
            final unit = product.baseUnit;
            final warehouseText =
                '${item.warehouseStock.format(allowDecimals: allow)} $unit';
            final salesText =
                '${item.salesStock.format(allowDecimals: allow)} $unit';
            final totalText =
                '${item.totalStock.format(allowDecimals: allow)} $unit';

            final activeVariantsCount = product.activeVariants.length;

            return DataRow(
              onSelectChanged: onSelectItem == null || isBusy
                  ? null
                  : (_) => onSelectItem!(item),
              cells: [
                DataCell(
                  Text(
                    product.sku.isNotEmpty ? product.sku : '—',
                    style: mutedStyle?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                DataCell(
                  capped(
                    260,
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppInsets.xs,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.name, style: nameStyle),
                          if (activeVariantsCount > 0)
                            Text(
                              '$activeVariantsCount ${activeVariantsCount == 1 ? 'variante' : 'variantes'}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                DataCell(capped(160, Text(item.categoryName))),
                DataCell(
                  stockCell(
                    value: warehouseText,
                    packageEquivalent: item.formatPackageEquivalent(
                      item.warehouseStock,
                    ),
                    accentColor: item.warehouseStock.isPositive
                        ? custom.feedbackInfo
                        : colors.onSurfaceVariant,
                  ),
                ),
                DataCell(
                  stockCell(
                    value: salesText,
                    packageEquivalent: item.formatPackageEquivalent(
                      item.salesStock,
                    ),
                    accentColor: item.salesStock.isPositive
                        ? custom.feedbackSuccess
                        : colors.onSurfaceVariant,
                  ),
                ),
                DataCell(
                  Text(
                    totalText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: item.totalStock.isPositive
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (canOperate)
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Comprar',
                          icon: Icon(
                            Icons.add_shopping_cart_rounded,
                            color: colors.primary,
                          ),
                          onPressed: isBusy
                              ? null
                              : () => onQuickMovement(
                                  item,
                                  MovementType.purchase,
                                ),
                        ),
                        IconButton(
                          tooltip: 'Surtir',
                          icon: Icon(
                            Icons.swap_horiz_rounded,
                            color: custom.feedbackInfo,
                          ),
                          onPressed: isBusy
                              ? null
                              : () => onQuickMovement(
                                  item,
                                  MovementType.transferToSales,
                                ),
                        ),
                        AppActionPopover(
                          headerLabel: 'Movimientos',
                          actions: [
                            if (onAllocateToVariant != null &&
                                product.hasActiveVariants &&
                                item.effectiveBaseTotalStock.isPositive)
                              AppPopoverAction(
                                icon: Icons.call_split_rounded,
                                title: 'Repartir a variante',
                                onTap: isBusy
                                    ? null
                                    : () => onAllocateToVariant!(item),
                              ),
                            AppPopoverAction(
                              icon: Icons.keyboard_return_rounded,
                              title: 'Devolver a Bodega',
                              onTap: isBusy
                                  ? null
                                  : () => onQuickMovement(
                                      item,
                                      MovementType.returnToWarehouse,
                                    ),
                            ),
                            AppPopoverAction(
                              icon: Icons.person_outline_rounded,
                              title: 'Uso interno',
                              onTap: isBusy
                                  ? null
                                  : () => onQuickMovement(
                                      item,
                                      MovementType.internalUse,
                                    ),
                            ),
                            AppPopoverAction(
                              icon: Icons.delete_outline_rounded,
                              title: 'Merma',
                              isDestructive: true,
                              onTap: isBusy
                                  ? null
                                  : () => onQuickMovement(
                                      item,
                                      MovementType.waste,
                                    ),
                            ),
                            AppPopoverAction(
                              icon: Icons.tune_rounded,
                              title: 'Ajuste manual',
                              onTap: isBusy
                                  ? null
                                  : () => onQuickMovement(
                                      item,
                                      MovementType.adjustment,
                                    ),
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
                  ),
              ],
            );
          })
          .toList(growable: false),
    );
  }
}
