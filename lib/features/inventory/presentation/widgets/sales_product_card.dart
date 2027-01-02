import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/product_variant.dart';
import '../../domain/entities/inventory_item.dart';

/// Entrada vendible proyectada para Ventas: un producto base o una variante activa.
final class SellableEntry {
  const SellableEntry({required this.item, this.variant});

  final InventoryItem item;
  final ProductVariant? variant;

  String get cardKey => '${item.product.id}:${variant?.id ?? 0}';

  String get displayName => item.product.name;

  String? get variantLabel => variant?.label;

  String get displaySku => (variant != null && variant!.sku.isNotEmpty)
      ? variant!.sku
      : item.product.sku;

  Money? get effectivePrice => item.product.effectiveSalePrice(variant);

  Quantity get salesStock => item.salesStockFor(variant);

  Quantity get warehouseStock => item.warehouseStockFor(variant);

  Quantity get totalStock => salesStock + warehouseStock;
}

/// Tarjeta vendible simplificada: imagen (placeholder), nombre (+ variante si aplica),
/// precio, existencias y botón limpio "Agregar al carrito" que abre el diálogo de cantidad.
class SalesProductCard extends StatelessWidget {
  const SalesProductCard({
    super.key,
    required this.entry,
    required this.inCartQuantity,
    required this.onAddPressed,
  });

  final SellableEntry entry;
  final Quantity? inCartQuantity;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = entry.item.product;
    final price = entry.effectivePrice;
    final salesStockText = entry.salesStock.format(
      allowDecimals: product.allowDecimals,
    );
    final warehouseStockText = entry.warehouseStock.format(
      allowDecimals: product.allowDecimals,
    );
    final inCart = inCartQuantity;
    final inCartText = inCart?.format(allowDecimals: product.allowDecimals);
    final subtitle = [
      if (entry.displaySku.isNotEmpty) entry.displaySku,
      entry.item.categoryName,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Container(
                  color: colors.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: Icon(
                    entry.variant != null
                        ? Icons.style_outlined
                        : Icons.image_outlined,
                    size: 32,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
              if (inCart != null && inCart.isPositive && inCartText != null)
                Positioned(
                  top: AppInsets.sm,
                  right: AppInsets.sm,
                  child: Semantics(
                    label: 'En carrito: $inCartText ${product.baseUnit}',
                    child: ExcludeSemantics(
                      child: Container(
                        key: ValueKey<String>(
                          'sales-cart-badge-${entry.cardKey}',
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppInsets.sm,
                          vertical: AppInsets.xs,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(color: colors.surface, width: 2),
                        ),
                        child: Text(
                          inCartText,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppInsets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    entry.displayName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (entry.variantLabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      entry.variantLabel!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppInsets.sm),
                  Wrap(
                    spacing: AppInsets.sm,
                    runSpacing: AppInsets.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        price != null
                            ? Formatters.formatMoney(price)
                            : 'Sin precio',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: price != null
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Venta: $salesStockText ${product.baseUnit}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      if (entry.warehouseStock.isPositive)
                        Text(
                          'Bodega: $warehouseStockText',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  const SizedBox(height: AppInsets.md),
                  FilledButton.tonalIcon(
                    key: ValueKey<String>('sales-add-btn-${entry.cardKey}'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                    onPressed: price == null ? null : onAddPressed,
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: const Text(
                      'Agregar al carrito',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
