import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../../inventory/domain/entities/product.dart';
import '../../../../inventory/domain/entities/product_variant.dart';
import '../../../../inventory/domain/entities/variant_attribute.dart';
import '../../../../inventory/domain/entities/inventory_item.dart';

/// Cabecera de producto dentro del diálogo/hoja: nombre, SKU opcional,
/// rango de precios, precio seleccionado y existencias disponibles.
class SaleProductInfoHeader extends StatelessWidget {
  const SaleProductInfoHeader({
    super.key,
    required this.productName,
    required this.sku,
    required this.priceRange,
    required this.selectedPrice,
    required this.unit,
    required this.salesText,
    this.warehouseText,
    this.generalText,
    required this.showInlineSku,
  });

  final String productName;
  final String sku;
  final String priceRange;
  final Money? selectedPrice;
  final String unit;
  final String salesText;
  final String? warehouseText;
  final String? generalText;
  final bool showInlineSku;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final stockParts = [
      'Venta: $salesText $unit',
      if (warehouseText != null) 'Bodega: $warehouseText',
      if (generalText != null) 'General: $generalText',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppInsets.sm,
          runSpacing: AppInsets.xs,
          children: [
            Wrap(
              spacing: AppInsets.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  productName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (showInlineSku && sku.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppInsets.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      sku,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            if (priceRange.isNotEmpty)
              Text(
                priceRange,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppInsets.xs),
        Wrap(
          spacing: AppInsets.md,
          runSpacing: AppInsets.xs,
          children: [
            if (selectedPrice != null)
              Text(
                'Seleccionado: ${Formatters.formatMoney(selectedPrice!)} / $unit',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            Text(
              stockParts.join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Carrusel horizontal de tarjetas de variante con precio, stock y estado seleccionado.
class SaleVariantCarousel extends StatelessWidget {
  const SaleVariantCarousel({
    super.key,
    required this.item,
    required this.variants,
    required this.selectedVariant,
    required this.remainingGeneral,
    required this.onSelect,
  });

  final InventoryItem item;
  final List<ProductVariant> variants;
  final ProductVariant? selectedVariant;
  final Quantity remainingGeneral;
  final ValueChanged<ProductVariant> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = item.product;
    final allow = product.allowDecimals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppInsets.sm,
          children: [
            Text(
              'Variante',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (variants.length > 2)
              Text(
                'Desliza (${variants.length} opciones)',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppInsets.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < variants.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppInsets.sm),
                  _VariantOptionCard(
                    variant: variants[i],
                    product: product,
                    selected: selectedVariant?.id == variants[i].id,
                    ownSales: item.salesStockFor(variants[i]),
                    ownWarehouse: item.warehouseStockFor(variants[i]),
                    remainingGeneral: remainingGeneral,
                    allowDecimals: allow,
                    onTap: () => onSelect(variants[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VariantOptionCard extends StatelessWidget {
  const _VariantOptionCard({
    required this.variant,
    required this.product,
    required this.selected,
    required this.ownSales,
    required this.ownWarehouse,
    required this.remainingGeneral,
    required this.allowDecimals,
    required this.onTap,
  });

  final ProductVariant variant;
  final Product product;
  final bool selected;
  final Quantity ownSales;
  final Quantity ownWarehouse;
  final Quantity remainingGeneral;
  final bool allowDecimals;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final price = product.effectiveSalePrice(variant);
    final generalForVariant = product.trackStockByVariant
        ? remainingGeneral
        : Quantity.zero;
    final totalAvail = ownSales + ownWarehouse + generalForVariant;
    final enabled = price != null && totalAvail.isPositive;

    final stockParts = <String>[
      'Venta: ${ownSales.format(allowDecimals: allowDecimals)}',
      if (product.trackStockByVariant && generalForVariant.isPositive)
        'Gral: ${generalForVariant.format(allowDecimals: allowDecimals)}'
      else if (ownWarehouse.isPositive)
        'Bod: ${ownWarehouse.format(allowDecimals: allowDecimals)}',
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 138, maxWidth: 185),
      child: Material(
        color: selected
            ? colors.primaryContainer.withValues(alpha: 0.35)
            : colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Opacity(
            opacity: enabled ? 1 : 0.48,
            child: Container(
              padding: const EdgeInsets.all(AppInsets.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(
                  color: selected ? colors.primary : colors.outlineVariant,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          variant.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: selected ? colors.primary : colors.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: AppInsets.xs),
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: colors.primary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    price != null
                        ? Formatters.formatMoney(price)
                        : 'Sin precio',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? colors.primary : colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    stockParts.join(' · '),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Acordeón de atributos opcionales (colapsado por defecto) con chips en
/// desplazamiento horizontal por atributo para no alargar verticalmente el modal.
class SaleOptionalAttributesBox extends StatefulWidget {
  const SaleOptionalAttributesBox({
    super.key,
    required this.attributes,
    required this.selectedByAttribute,
    required this.onToggle,
  });

  final List<VariantAttribute> attributes;
  final Map<String, VariantAttributeValue> selectedByAttribute;
  final ValueChanged<VariantAttributeValue> onToggle;

  @override
  State<SaleOptionalAttributesBox> createState() =>
      _SaleOptionalAttributesBoxState();
}

class _SaleOptionalAttributesBoxState extends State<SaleOptionalAttributesBox> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selectedNames = [
      for (final attr in widget.attributes)
        ?widget.selectedByAttribute[attr.id]?.name,
    ];

    Widget buildGroup(VariantAttribute attr) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            attr.name,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < attr.activeValues.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppInsets.xs),
                  FilterChip(
                    label: Text(attr.activeValues[i].name),
                    selected:
                        widget.selectedByAttribute[attr.id]?.id ==
                        attr.activeValues[i].id,
                    onSelected: (_) => widget.onToggle(attr.activeValues[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppInsets.md,
                  vertical: AppInsets.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Detalles opcionales',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selectedNames.isEmpty
                                ? 'Opcional (${widget.attributes.length} ${widget.attributes.length == 1 ? 'atributo' : 'atributos'})'
                                : selectedNames.join(' · '),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: selectedNames.isEmpty
                                  ? colors.onSurfaceVariant
                                  : colors.primary,
                              fontWeight: selectedNames.isEmpty
                                  ? null
                                  : FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppInsets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.attributes.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppInsets.md),
                    buildGroup(widget.attributes[i]),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
