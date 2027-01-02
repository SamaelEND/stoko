import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/product_variant.dart';
import '../../../catalogs/domain/entities/variant_attribute.dart';
import '../../domain/entities/inventory_item.dart';

/// Resultado confirmado al agregar un producto o variante al carrito.
final class SaleAddToCartResult {
  const SaleAddToCartResult({required this.quantity, this.selectedDetail});

  final Quantity quantity;
  final String? selectedDetail;
}

/// Diálogo único para ingresar cantidad (y atributos opcionales si aplica)
/// antes de agregar al carrito. Advierte si la cantidad rebasa el stock en Venta
/// pero alcanza tomando el faltante desde Bodega.
Future<SaleAddToCartResult?> showSaleAddToCartDialog({
  required BuildContext context,
  required InventoryItem item,
  ProductVariant? variant,
  Quantity? alreadyInCart,
  List<VariantAttribute> optionalAttributes = const [],
}) {
  return showAppDialog<SaleAddToCartResult>(
    context: context,
    builder: (_) => _SaleAddToCartDialog(
      item: item,
      variant: variant,
      alreadyInCart: alreadyInCart ?? Quantity.zero,
      optionalAttributes: optionalAttributes,
    ),
  );
}

class _SaleAddToCartDialog extends StatefulWidget {
  const _SaleAddToCartDialog({
    required this.item,
    this.variant,
    required this.alreadyInCart,
    required this.optionalAttributes,
  });

  final InventoryItem item;
  final ProductVariant? variant;
  final Quantity alreadyInCart;
  final List<VariantAttribute> optionalAttributes;

  @override
  State<_SaleAddToCartDialog> createState() => _SaleAddToCartDialogState();
}

class _SaleAddToCartDialogState extends State<_SaleAddToCartDialog> {
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );
  final Map<int, VariantAttributeValue> _selectedOptional = {};
  String? _errorMessage;

  Quantity get _availableSales => widget.item.salesStockFor(widget.variant);

  Quantity get _availableWarehouse =>
      widget.item.warehouseStockFor(widget.variant);

  Quantity get _totalAvailable => _availableSales + _availableWarehouse;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  Quantity? _parseQuantity() {
    try {
      final qty = Quantity.parse(_quantityController.text);
      return qty.isPositive ? qty : null;
    } on FormatException {
      return null;
    }
  }

  void _step(int delta) {
    final current = _parseQuantity() ?? Quantity.fromInt(1);
    var next = current + Quantity.fromInt(delta);
    if (!next.isPositive) next = Quantity.fromInt(1);
    setState(() {
      _errorMessage = null;
      _quantityController.text = next.format(
        allowDecimals: widget.item.product.allowDecimals,
      );
    });
  }

  void _confirm() {
    final qty = _parseQuantity();
    if (qty == null) {
      setState(() => _errorMessage = 'Ingresa una cantidad mayor a cero.');
      return;
    }
    if (!widget.item.product.allowDecimals && !qty.value.isInteger) {
      setState(
        () =>
            _errorMessage = '${widget.item.product.name} no permite decimales.',
      );
      return;
    }
    final projected = qty + widget.alreadyInCart;
    if (_totalAvailable.compareTo(projected) < 0) {
      final salesText = _availableSales.format(
        allowDecimals: widget.item.product.allowDecimals,
      );
      final warehouseText = _availableWarehouse.format(
        allowDecimals: widget.item.product.allowDecimals,
      );
      setState(
        () => _errorMessage = _availableWarehouse.isPositive
            ? 'No hay existencias suficientes (Venta: $salesText, Bodega: $warehouseText ${widget.item.product.baseUnit}).'
            : 'No hay suficientes existencias en Venta (disponible: $salesText ${widget.item.product.baseUnit}).',
      );
      return;
    }

    final detailParts = widget.optionalAttributes
        .map((a) => _selectedOptional[a.id]?.name)
        .whereType<String>()
        .toList(growable: false);
    Navigator.of(context).pop(
      SaleAddToCartResult(
        quantity: qty,
        selectedDetail: detailParts.isEmpty ? null : detailParts.join(' · '),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = widget.item.product;
    final price = product.effectiveSalePrice(widget.variant);
    final salesText = _availableSales.format(
      allowDecimals: product.allowDecimals,
    );
    final warehouseText = _availableWarehouse.format(
      allowDecimals: product.allowDecimals,
    );
    final parsed = _parseQuantity();
    final projected = parsed == null ? null : parsed + widget.alreadyInCart;
    final needsWarehouse =
        projected != null &&
        projected.compareTo(_availableSales) > 0 &&
        projected.compareTo(_totalAvailable) <= 0;
    final shortfall = needsWarehouse ? projected - _availableSales : null;
    final exceedsTotal =
        projected != null && projected.compareTo(_totalAvailable) > 0;

    // Solo muestra los atributos opcionales explícitamente habilitados para este producto
    // (omitiendo los que ya vienen fijos en la variante seleccionada).
    final allowedAttrIds = product.optionalAttributeIds.toSet();
    final variantAttrIds =
        widget.variant?.attributeValues.map((v) => v.attributeId).toSet() ??
        const <int>{};
    final extraAttrs = widget.optionalAttributes
        .where(
          (a) =>
              a.isActive &&
              a.activeValues.isNotEmpty &&
              allowedAttrIds.contains(a.id) &&
              !variantAttrIds.contains(a.id),
        )
        .toList(growable: false);

    return AppDialog(
      title: 'Agregar al carrito',
      confirmText: 'Agregar',
      maxWidth: AppLayout.compactMaxWidth,
      errorMessage: _errorMessage,
      onConfirm: exceedsTotal ? null : _confirm,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            product.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (widget.variant != null) ...[
            const SizedBox(height: AppInsets.xs),
            Text(
              '${widget.variant!.label} · ${widget.variant!.sku}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.md,
            runSpacing: AppInsets.xs,
            children: [
              if (price != null)
                Text(
                  '${Formatters.formatMoney(price)} / ${product.baseUnit}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(
                'Venta: $salesText ${product.baseUnit}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (_availableWarehouse.isPositive)
                Text(
                  'Bodega: $warehouseText ${product.baseUnit}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppInsets.lg),
          Row(
            children: [
              IconButton.outlined(
                tooltip: 'Disminuir cantidad',
                onPressed: () => _step(-1),
                icon: const Icon(Icons.remove_rounded),
              ),
              const SizedBox(width: AppInsets.sm),
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: product.allowDecimals,
                  ),
                  onChanged: (_) => setState(() => _errorMessage = null),
                  onSubmitted: (_) {
                    if (!exceedsTotal) _confirm();
                  },
                  decoration: InputDecoration(
                    labelText: 'Cantidad (${product.baseUnit})',
                  ),
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              IconButton.outlined(
                tooltip: 'Aumentar cantidad',
                onPressed: () => _step(1),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          if (needsWarehouse && shortfall != null) ...[
            const SizedBox(height: AppInsets.md),
            Container(
              padding: const EdgeInsets.all(AppInsets.md),
              decoration: BoxDecoration(
                color: colors.tertiaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: colors.onTertiaryContainer,
                  ),
                  const SizedBox(width: AppInsets.sm),
                  Expanded(
                    child: Text(
                      'No hay suficiente en Venta (disponible: $salesText ${product.baseUnit}). '
                      'Se tomarán automáticamente ${shortfall.format(allowDecimals: product.allowDecimals)} '
                      '${product.baseUnit} desde Bodega al confirmar la venta.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onTertiaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (exceedsTotal) ...[
            const SizedBox(height: AppInsets.md),
            Container(
              padding: const EdgeInsets.all(AppInsets.md),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(AppRadii.card),
              ),
              child: Text(
                _availableWarehouse.isPositive
                    ? 'Supera las existencias totales (Venta: $salesText, Bodega: $warehouseText ${product.baseUnit}).'
                    : 'No llega a esa cantidad en Venta (disponible: $salesText ${product.baseUnit}).',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (extraAttrs.isNotEmpty) ...[
            const SizedBox(height: AppInsets.lg),
            Text(
              'Detalle opcional',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppInsets.xs),
            for (final attr in extraAttrs) ...[
              Text(
                attr.name,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppInsets.xs),
              Wrap(
                spacing: AppInsets.xs,
                runSpacing: AppInsets.xs,
                children: [
                  for (final val in attr.activeValues)
                    FilterChip(
                      label: Text(val.name),
                      selected: _selectedOptional[attr.id]?.id == val.id,
                      onSelected: (_) => setState(() {
                        if (_selectedOptional[attr.id]?.id == val.id) {
                          _selectedOptional.remove(attr.id);
                        } else {
                          _selectedOptional[attr.id] = val;
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppInsets.sm),
            ],
          ],
        ],
      ),
    );
  }
}
