import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../domain/entities/inventory_item.dart';

/// Tarjeta vendible de un producto: imagen (placeholder), nombre, precio,
/// stock en Venta, selector de cantidad y botón para agregarlo al carrito.
class SalesProductCard extends StatefulWidget {
  const SalesProductCard({
    super.key,
    required this.item,
    required this.inCartQuantity,
    required this.onAdd,
  });

  final InventoryItem item;
  final Quantity? inCartQuantity;

  /// Recibe la cantidad capturada como texto; devuelve `true` si se agregó.
  final bool Function(String rawQuantity) onAdd;

  @override
  State<SalesProductCard> createState() => _SalesProductCardState();
}

class _SalesProductCardState extends State<SalesProductCard> {
  final _quantityController = TextEditingController(text: '1');

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _step(int delta) {
    Quantity current;
    try {
      current = Quantity.parse(_quantityController.text);
    } on FormatException {
      current = Quantity.fromInt(1);
    }
    var next = current + Quantity.fromInt(delta);
    if (!next.isPositive) next = Quantity.fromInt(1);
    _quantityController.text = next.format(
      allowDecimals: widget.item.product.allowDecimals,
    );
  }

  void _submit() {
    final added = widget.onAdd(_quantityController.text);
    if (added) {
      _quantityController.text = '1';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = widget.item.product;
    final price = product.salePrice;
    final stockText = widget.item.salesStock.format(
      allowDecimals: product.allowDecimals,
    );
    final inCart = widget.inCartQuantity;
    final inCartText = inCart?.format(allowDecimals: product.allowDecimals);
    final subtitle = [
      if (product.sku.isNotEmpty) product.sku,
      widget.item.categoryName,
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
                    Icons.image_outlined,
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
                        key: ValueKey<String>('sales-cart-badge-${product.id}'),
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
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppInsets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  product.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: AppInsets.sm),
                Text(
                  price == null
                      ? 'Sin precio'
                      : '${Formatters.formatMoney(price)} / ${product.baseUnit}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: price == null ? colors.error : colors.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppInsets.xs),
                Text(
                  'Disponible en Venta: $stockText ${product.baseUnit}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppInsets.sm),
                _QuantityStepper(
                  controller: _quantityController,
                  allowDecimals: product.allowDecimals,
                  enabled: price != null,
                  onStep: _step,
                ),
                const SizedBox(height: AppInsets.sm),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.sm,
                      ),
                    ),
                    onPressed: price == null ? null : _submit,
                    child: const Text(
                      'Agregar al carrito',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.controller,
    required this.allowDecimals,
    required this.enabled,
    required this.onStep,
  });

  final TextEditingController controller;
  final bool allowDecimals;
  final bool enabled;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.field),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              Quantity? parsed;
              try {
                parsed = Quantity.parse(value.text);
              } on FormatException {
                parsed = null;
              }
              final canDecrement =
                  enabled &&
                  parsed != null &&
                  (parsed - Quantity.fromInt(1)).isPositive;
              return IconButton(
                tooltip: 'Disminuir cantidad',
                onPressed: canDecrement ? () => onStep(-1) : null,
                icon: const Icon(Icons.remove_rounded),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: EdgeInsets.zero,
              );
            },
          ),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.numberWithOptions(
                decimal: allowDecimals,
              ),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: AppInsets.sm),
                hintText: '1',
              ),
            ),
          ),
          IconButton(
            tooltip: 'Aumentar cantidad',
            onPressed: enabled ? () => onStep(1) : null,
            icon: const Icon(Icons.add_rounded),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
