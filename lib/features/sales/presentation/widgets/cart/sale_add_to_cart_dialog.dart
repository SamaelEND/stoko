import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../../inventory/domain/entities/product_variant.dart';
import '../../../../inventory/domain/entities/variant_attribute.dart';
import '../../../../inventory/domain/entities/inventory_item.dart';
import '../../cubit/sale_cart_cubit.dart';
import '../../cubit/sale_cart_state.dart';
import 'sale_add_to_cart_controls.dart';
import 'sale_add_to_cart_layouts.dart';
import 'sale_add_to_cart_parts.dart';
import 'sales_checkout_flow.dart';

/// Abre el diálogo/hoja adaptativa para agregar un producto (o múltiples variantes
/// sin cerrar) al carrito:
/// - Móvil (`isCompact`): `showAppBottomSheet` con footer fijo.
/// - Escritorio/Tablet: `showAppDialog` en 2 columnas si tiene variantes/opcionales,
///   o diálogo compacto de 1 columna si es producto simple.
Future<void> showSaleAddToCartDialog({
  required BuildContext context,
  required SaleCartCubit cartCubit,
  required InventoryItem item,
  List<VariantAttribute> optionalAttributes = const [],
}) {
  if (context.isCompact) {
    return showAppBottomSheet<void>(
      context: context,
      builder: (_) => BlocProvider<SaleCartCubit>.value(
        value: cartCubit,
        child: _SaleAddToCartContent(
          item: item,
          optionalAttributes: optionalAttributes,
          isMobileSheet: true,
        ),
      ),
    );
  }
  return showAppDialog<void>(
    context: context,
    builder: (_) => BlocProvider<SaleCartCubit>.value(
      value: cartCubit,
      child: _SaleAddToCartContent(
        item: item,
        optionalAttributes: optionalAttributes,
        isMobileSheet: false,
      ),
    ),
  );
}

class _SaleAddToCartContent extends StatefulWidget {
  const _SaleAddToCartContent({
    required this.item,
    required this.optionalAttributes,
    required this.isMobileSheet,
  });

  final InventoryItem item;
  final List<VariantAttribute> optionalAttributes;
  final bool isMobileSheet;

  @override
  State<_SaleAddToCartContent> createState() => _SaleAddToCartContentState();
}

class _SaleAddToCartContentState extends State<_SaleAddToCartContent> {
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );
  final Map<String, VariantAttributeValue> _selectedOptional = {};
  ProductVariant? _selectedVariant;
  int _addedInSession = 0;
  String? _errorMessage;

  List<ProductVariant> get _variants => widget.item.product.activeVariants;

  bool get _hasVariants => _variants.isNotEmpty;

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
    final next =
        (_parseQuantity() ?? Quantity.fromInt(1)) + Quantity.fromInt(delta);
    final safe = next.isPositive ? next : Quantity.fromInt(1);
    setState(() {
      _errorMessage = null;
      _quantityController.text = safe.format(
        allowDecimals: widget.item.product.allowDecimals,
      );
    });
  }

  String _priceRangeLabel() {
    final product = widget.item.product;
    final prices = _hasVariants
        ? [for (final v in _variants) ?product.effectiveSalePrice(v)]
        : [?product.salePrice];
    if (prices.isEmpty) return '';
    Money minP = prices.first;
    Money maxP = prices.first;
    for (final p in prices.skip(1)) {
      if (p.value < minP.value) minP = p;
      if (p.value > maxP.value) maxP = p;
    }
    if (minP.value == maxP.value) {
      return '${Formatters.formatMoney(minP)} / ${product.baseUnit}';
    }
    return '${Formatters.formatMoney(minP)} – ${Formatters.formatMoney(maxP)} / ${product.baseUnit}';
  }

  bool _addCurrentSelection(SaleCartCubit cartCubit) {
    final product = widget.item.product;
    if (_hasVariants && _selectedVariant == null) {
      setState(() => _errorMessage = 'Selecciona una variante.');
      return false;
    }
    final qty = _parseQuantity();
    if (qty == null) {
      setState(() => _errorMessage = 'Ingresa una cantidad mayor a cero.');
      return false;
    }
    if (!product.allowDecimals && !qty.value.isInteger) {
      setState(() => _errorMessage = '${product.name} no permite decimales.');
      return false;
    }
    final detailParts = widget.optionalAttributes
        .where((a) => product.optionalAttributeIds.contains(a.id))
        .map((a) => _selectedOptional[a.id]?.name)
        .whereType<String>()
        .toList(growable: false);
    final error = cartCubit.addItem(
      widget.item,
      qty,
      variant: _selectedVariant,
      selectedDetail: detailParts.isEmpty ? null : detailParts.join(' · '),
    );
    if (error != null) {
      setState(() => _errorMessage = error);
      return false;
    }
    setState(() {
      _addedInSession++;
      _errorMessage = null;
      _quantityController.text = '1';
      _selectedOptional.clear();
      // Deseleccionar variante tras agregar evita confirmar la misma dos veces.
      if (_hasVariants) _selectedVariant = null;
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleCartCubit, SaleCartState>(
      builder: (context, cartState) {
        final colors = Theme.of(context).colorScheme;
        final cartCubit = context.read<SaleCartCubit>();
        final product = widget.item.product;
        final allow = product.allowDecimals;
        final unit = product.baseUnit;

        final activeVariant = _selectedVariant;
        final hasSelection = !_hasVariants || activeVariant != null;
        final price = hasSelection
            ? product.effectiveSalePrice(activeVariant)
            : null;
        final availSales = hasSelection
            ? widget.item.salesStockFor(activeVariant)
            : widget.item.salesStock;
        final availWarehouse = hasSelection
            ? widget.item.warehouseStockFor(activeVariant)
            : widget.item.warehouseStock;
        final ownTotal = availSales + availWarehouse;
        final productGeneralTotal = product.trackStockByVariant
            ? widget.item.effectiveBaseTotalStock
            : Quantity.zero;
        final remainingGeneralRaw =
            productGeneralTotal -
            cartCubit.generalFallbackUsedForProduct(product.id);
        final remainingGeneral = remainingGeneralRaw.isPositive
            ? remainingGeneralRaw
            : Quantity.zero;
        final totalAvailable =
            ownTotal +
            (activeVariant != null ? remainingGeneral : Quantity.zero);

        final alreadyInCart = hasSelection
            ? (cartState.quantityInCartFor(
                    product.id,
                    variantId: product.trackStockByVariant
                        ? activeVariant?.id
                        : null,
                  ) ??
                  Quantity.zero)
            : Quantity.zero;
        final parsedQty = _parseQuantity();
        final projected = (hasSelection && parsedQty != null)
            ? parsedQty + alreadyInCart
            : null;
        final subtotal = (price != null && parsedQty != null)
            ? Money(price.value * parsedQty.value)
            : null;

        final needsOwnWarehouse =
            projected != null &&
            projected.compareTo(availSales) > 0 &&
            projected.compareTo(ownTotal) <= 0;
        final needsGeneral =
            projected != null &&
            projected.compareTo(ownTotal) > 0 &&
            projected.compareTo(totalAvailable) <= 0;
        final exceedsTotal =
            projected != null && projected.compareTo(totalAvailable) > 0;
        final canAdd = hasSelection && price != null && !exceedsTotal;

        final salesText = availSales.format(allowDecimals: allow);
        final warehouseText = availWarehouse.format(allowDecimals: allow);
        final generalText = remainingGeneral.format(allowDecimals: allow);

        final allowedAttrIds = product.optionalAttributeIds.toSet();
        final variantAttrIds =
            activeVariant?.attributeValues.map((v) => v.attributeId).toSet() ??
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

        final productCartLines = cartState.lines
            .where((l) => l.product.id == product.id)
            .toList(growable: false);
        final summaryParts = [
          if (_hasVariants && activeVariant == null)
            'Selecciona una variante'
          else if (activeVariant != null)
            activeVariant.label
          else
            product.name,
          for (final attr in extraAttrs) ?_selectedOptional[attr.id]?.name,
        ];

        Widget? noticeWidget;
        if (_errorMessage != null) {
          noticeWidget = SaleNoticeBanner(
            background: colors.errorContainer,
            foreground: colors.onErrorContainer,
            icon: Icons.error_outline_rounded,
            text: _errorMessage!,
          );
        } else if (exceedsTotal) {
          noticeWidget = SaleNoticeBanner(
            background: colors.errorContainer,
            foreground: colors.onErrorContainer,
            icon: Icons.error_outline_rounded,
            text:
                'Supera existencias (Venta: $salesText${availWarehouse.isPositive ? ', Bodega: $warehouseText' : ''}${remainingGeneral.isPositive ? ', General: $generalText' : ''} $unit).',
          );
        } else if (needsGeneral) {
          final shortfall = (projected - ownTotal).format(allowDecimals: allow);
          noticeWidget = SaleNoticeBanner(
            background: colors.tertiaryContainer,
            foreground: colors.onTertiaryContainer,
            icon: Icons.warning_amber_rounded,
            text:
                '${activeVariant?.label ?? product.name} sin stock propio suficiente. Se tomarán $shortfall $unit desde stock General.',
          );
        } else if (needsOwnWarehouse) {
          final shortfall = (projected - availSales).format(
            allowDecimals: allow,
          );
          noticeWidget = SaleNoticeBanner(
            background: colors.tertiaryContainer,
            foreground: colors.onTertiaryContainer,
            icon: Icons.warning_amber_rounded,
            text:
                'En Venta hay $salesText $unit. Se tomarán $shortfall $unit desde Bodega.',
          );
        }

        void confirmAndClose() {
          if (canAdd && _addCurrentSelection(cartCubit)) {
            Navigator.of(context).pop();
          }
        }

        final isDoneMode =
            _hasVariants && _addedInSession > 0 && activeVariant == null;
        final isRichMode = _hasVariants || extraAttrs.isNotEmpty;

        final String primaryLabel;
        if (isDoneMode) {
          primaryLabel = 'Listo';
        } else if (!_hasVariants) {
          primaryLabel = 'Agregar';
        } else if (activeVariant == null) {
          primaryLabel = 'Agregar al carrito';
        } else {
          primaryLabel = 'Agregar y cerrar';
        }

        final VoidCallback? onPrimaryPressed;
        if (isDoneMode) {
          onPrimaryPressed = () => Navigator.of(context).pop();
        } else if (canAdd) {
          onPrimaryPressed = confirmAndClose;
        } else {
          onPrimaryPressed = null;
        }

        final String? desktopSecondaryLabel = isDoneMode
            ? null
            : (_addedInSession > 0 ? 'Cerrar' : 'Cancelar');

        final productHeader = SaleProductInfoHeader(
          productName: product.name,
          sku: product.sku,
          priceRange: _priceRangeLabel(),
          selectedPrice: price,
          unit: unit,
          salesText: salesText,
          warehouseText: availWarehouse.isPositive ? warehouseText : null,
          generalText: remainingGeneral.isPositive ? generalText : null,
          showInlineSku: widget.isMobileSheet,
        );

        final variantCarousel = _hasVariants
            ? SaleVariantCarousel(
                item: widget.item,
                variants: _variants,
                selectedVariant: _selectedVariant,
                remainingGeneral: remainingGeneral,
                onSelect: (v) => setState(() {
                  // Permite deseleccionar tocando de nuevo la variante activa.
                  _selectedVariant = _selectedVariant?.id == v.id ? null : v;
                  _errorMessage = null;
                }),
              )
            : null;

        final optionalBox = extraAttrs.isEmpty
            ? null
            : SaleOptionalAttributesBox(
                attributes: extraAttrs,
                selectedByAttribute: _selectedOptional,
                onToggle: (val) => setState(() {
                  if (_selectedOptional[val.attributeId]?.id == val.id) {
                    _selectedOptional.remove(val.attributeId);
                  } else {
                    _selectedOptional[val.attributeId] = val;
                  }
                }),
              );

        if (widget.isMobileSheet) {
          return SaleMobileAddToCartSheet(
            productName: product.name,
            unit: unit,
            allowDecimals: allow,
            hasVariants: _hasVariants,
            productHeader: productHeader,
            variantCarousel: variantCarousel,
            optionalBox: optionalBox,
            noticeWidget: noticeWidget,
            productCartLines: productCartLines,
            subtotal: subtotal,
            quantityController: _quantityController,
            canAdd: canAdd,
            primaryLabel: primaryLabel,
            onRemoveLine: cartCubit.removeLineKey,
            onStep: _step,
            onQuantityChanged: (_) => setState(() => _errorMessage = null),
            onAddAndKeep: () => _addCurrentSelection(cartCubit),
            onPrimaryPressed: onPrimaryPressed,
          );
        }

        if (!isRichMode) {
          return AppDialog(
            title: 'Agregar al carrito',
            cancelText: 'Cancelar',
            confirmText: primaryLabel,
            maxWidth: AppLayout.compactMaxWidth,
            onConfirm: onPrimaryPressed,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                productHeader,
                const SizedBox(height: AppInsets.lg),
                SaleQuantityControlRow(
                  unit: unit,
                  allowDecimals: allow,
                  controller: _quantityController,
                  subtitle: subtotal != null
                      ? 'Subtotal: ${Formatters.formatMoney(subtotal)}'
                      : 'Ajusta la cantidad',
                  subtitleColor: subtotal != null ? colors.primary : null,
                  autofocus: true,
                  onStep: _step,
                  onChanged: (_) => setState(() => _errorMessage = null),
                  onSubmitted: () => onPrimaryPressed?.call(),
                ),
                if (noticeWidget != null) ...[
                  const SizedBox(height: AppInsets.md),
                  noticeWidget,
                ],
              ],
            ),
          );
        }

        final pillText = [
          if (product.sku.isNotEmpty) product.sku,
          widget.item.categoryName,
        ].join(' · ');

        return SaleDesktopTwoColumnDialog(
          pillText: pillText,
          productName: product.name,
          allowDecimals: allow,
          hasVariants: _hasVariants,
          productHeader: productHeader,
          variantCarousel: variantCarousel,
          optionalBox: optionalBox,
          quantityControl: SaleQuantityControlRow(
            unit: unit,
            allowDecimals: allow,
            controller: _quantityController,
            subtitle: 'Ajusta piezas o ingresa el número',
            onStep: _step,
            onChanged: (_) => setState(() => _errorMessage = null),
            onSubmitted: () => onPrimaryPressed?.call(),
          ),
          noticeWidget: noticeWidget,
          productCartLines: productCartLines,
          summaryLabel: summaryParts.join(' · '),
          subtotal: subtotal,
          canAdd: canAdd,
          secondaryLabel: desktopSecondaryLabel,
          primaryLabel: primaryLabel,
          onRemoveLine: cartCubit.removeLineKey,
          onAddAndKeep: () => _addCurrentSelection(cartCubit),
          onPrimaryPressed: onPrimaryPressed,
        );
      },
    );
  }
}
