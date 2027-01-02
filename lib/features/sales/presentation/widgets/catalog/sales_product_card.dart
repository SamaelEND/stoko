import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../../inventory/domain/entities/product_variant.dart';
import '../../../../inventory/domain/entities/inventory_item.dart';

/// Entrada vendible proyectada para Ventas: siempre 1 tarjeta por producto
/// (sus variantes se eligen en el modal al presionar "Agregar al carrito").
final class SellableEntry {
  const SellableEntry({required this.item, this.variant});

  final InventoryItem item;
  final ProductVariant? variant;

  String get cardKey => '${item.product.id}:${variant?.id ?? 0}';

  String get displayName => item.product.name;

  int get activeVariantsCount => item.product.activeVariants.length;

  String get displaySku => item.product.sku;

  /// Precios efectivos disponibles del producto y sus variantes activas.
  List<Money> get _availablePrices {
    final product = item.product;
    if (variant != null) {
      final p = product.effectiveSalePrice(variant);
      return p == null ? const [] : [p];
    }
    final activeVariants = product.activeVariants;
    if (activeVariants.isEmpty) {
      return product.salePrice == null ? const [] : [product.salePrice!];
    }
    return [for (final v in activeVariants) ?product.effectiveSalePrice(v)];
  }

  bool get hasAnyPrice => _availablePrices.isNotEmpty;

  String get priceLabel {
    final prices = _availablePrices;
    if (prices.isEmpty) return 'Sin precio';
    Money minPrice = prices.first;
    Money maxPrice = prices.first;
    for (final p in prices.skip(1)) {
      if (p.value < minPrice.value) minPrice = p;
      if (p.value > maxPrice.value) maxPrice = p;
    }
    if (minPrice.value == maxPrice.value) {
      return Formatters.formatMoney(minPrice);
    }
    return 'Desde ${Formatters.formatMoney(minPrice)}';
  }

  Quantity get salesStock => item.product.trackStockByVariant
      ? item.salesStock
      : item.effectiveBaseSalesStock;

  Quantity get warehouseStock => item.product.trackStockByVariant
      ? item.warehouseStock
      : item.effectiveBaseWarehouseStock;

  Quantity get totalStock => salesStock + warehouseStock;
}

/// Tarjeta vendible simplificada: 1 tarjeta por producto con imagen (placeholder),
/// badge de cantidad en carrito, badge de variantes (si tiene), precio exacto o
/// "Desde $X", existencias y botón limpio "Agregar al carrito".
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
    final variantsCount = entry.activeVariantsCount;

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
                    variantsCount > 0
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
                  Wrap(
                    spacing: AppInsets.xs,
                    runSpacing: AppInsets.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        entry.displayName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (variantsCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppInsets.xs,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            '$variantsCount ${variantsCount == 1 ? 'variante' : 'variantes'}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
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
                        entry.priceLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: entry.hasAnyPrice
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
                    onPressed: entry.hasAnyPrice ? onAddPressed : null,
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
