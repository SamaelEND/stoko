import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../../core/presentation/sheets/app_detail_sheet.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/product_variant.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/entities/movement_type.dart';
import 'inventory_variant_sections.dart';

/// Detalle adaptativo de existencias de un producto dentro de un punto de servicio:
/// panel lateral derecho en escritorio/tablet y pantalla completa en móvil.
/// Muestra totales, stock general, control de existencias por variante, desglose
/// Bodega/Venta por variante y acciones directas.
Future<void> showInventoryDetailSheet({
  required BuildContext context,
  required InventoryItem item,
  required bool canOperate,
  required void Function(MovementType type, ProductVariant? variant)
  onQuickMovement,
  required void Function(ProductVariant? initialTargetVariant)
  onAllocateToVariant,
  Future<String?> Function(bool enabled)? onToggleTrackStockByVariant,
  Future<String?> Function()? onConsolidateToGeneral,
}) {
  return showAppDetailSheet<void>(
    context: context,
    builder: (sheetContext) => _InventoryDetailContent(
      item: item,
      canOperate: canOperate,
      onQuickMovement: (type, variant) {
        Navigator.of(sheetContext).pop();
        onQuickMovement(type, variant);
      },
      onAllocateToVariant: (target) {
        Navigator.of(sheetContext).pop();
        onAllocateToVariant(target);
      },
      onToggleTrackStockByVariant: onToggleTrackStockByVariant,
      onConsolidateToGeneral: onConsolidateToGeneral == null
          ? null
          : () async {
              final error = await onConsolidateToGeneral();
              if (error == null && sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
              return error;
            },
    ),
  );
}

class _InventoryDetailContent extends StatefulWidget {
  const _InventoryDetailContent({
    required this.item,
    required this.canOperate,
    required this.onQuickMovement,
    required this.onAllocateToVariant,
    this.onToggleTrackStockByVariant,
    this.onConsolidateToGeneral,
  });

  final InventoryItem item;
  final bool canOperate;
  final void Function(MovementType type, ProductVariant? variant)
  onQuickMovement;
  final void Function(ProductVariant? initialTargetVariant) onAllocateToVariant;
  final Future<String?> Function(bool enabled)? onToggleTrackStockByVariant;
  final Future<String?> Function()? onConsolidateToGeneral;

  @override
  State<_InventoryDetailContent> createState() =>
      _InventoryDetailContentState();
}

class _InventoryDetailContentState extends State<_InventoryDetailContent> {
  late bool _trackStockByVariant;
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    _trackStockByVariant = widget.item.product.trackStockByVariant;
  }

  Future<bool> _setTrackStock(bool enabled) async {
    final handler = widget.onToggleTrackStockByVariant;
    if (handler == null || _isToggling) return false;
    if (!enabled && widget.item.hasVariantStock) {
      final confirmed = await showAppConfirmDialog(
        context: context,
        title: 'Desactivar existencias por variante',
        message:
            'Los saldos actuales de cada variante se conservarán guardados. '
            'Mientras esté desactivado, Ventas usará solo el stock General; '
            'si deseas juntarlos, usa "Regresar a General".',
        confirmLabel: 'Desactivar',
      );
      if (!confirmed || !mounted) return false;
    }
    setState(() => _isToggling = true);
    final error = await handler(enabled);
    if (!mounted) return error == null;
    setState(() {
      _isToggling = false;
      if (error == null) _trackStockByVariant = enabled;
    });
    return error == null;
  }

  Future<void> _handleConsolidateToGeneral() async {
    final handler = widget.onConsolidateToGeneral;
    if (handler == null || _isToggling) return;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Regresar existencias a General',
      message:
          'Se sumará la Bodega de todas las variantes a Bodega general y '
          'su Venta a Venta general en "${widget.item.product.name}". '
          'El total del punto no cambia.',
      confirmLabel: 'Regresar a General',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isToggling = true);
    await handler();
    if (mounted) setState(() => _isToggling = false);
  }

  Future<void> _handleVariantMovement(
    MovementType type,
    ProductVariant variant,
  ) async {
    if (_trackStockByVariant) {
      widget.onQuickMovement(type, variant);
      return;
    }
    final actionLabel = switch (type) {
      MovementType.purchase => 'comprar',
      MovementType.transferToSales => 'surtir',
      MovementType.returnToWarehouse => 'devolver a bodega',
      _ => 'operar existencias',
    };
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Activar existencias por variante',
      message:
          'Para $actionLabel directamente en "${variant.label}", primero activa '
          'el control de existencias por variante en "${widget.item.product.name}".',
      confirmLabel: 'Activar y continuar',
    );
    if (!confirmed || !mounted) return;
    final activated = await _setTrackStock(true);
    if (!activated || !mounted) return;
    widget.onQuickMovement(type, variant);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final item = widget.item;
    final product = item.product;
    final allow = product.allowDecimals;
    final unit = product.baseUnit;
    final subtitle = [
      if (product.sku.isNotEmpty) product.sku,
      item.categoryName,
    ].join(' · ');

    final visibleVariants = product.variants
        .where(
          (v) =>
              v.isActive ||
              (item.variantStocks[v.id]?.totalStock.isPositive ?? false),
        )
        .toList(growable: false);
    final hasVariantsSection =
        visibleVariants.isNotEmpty || item.variantStocks.isNotEmpty;
    final canAllocate =
        widget.canOperate &&
        product.hasActiveVariants &&
        item.effectiveBaseTotalStock.isPositive;

    final warehouseText =
        '${item.warehouseStock.format(allowDecimals: allow)} $unit';
    final salesText = '${item.salesStock.format(allowDecimals: allow)} $unit';
    final totalText = '${item.totalStock.format(allowDecimals: allow)} $unit';
    final warehousePkg = item.formatPackageEquivalent(item.warehouseStock);
    final salesPkg = item.formatPackageEquivalent(item.salesStock);

    return AppDetailLayout(
      title: product.name,
      subtitle: subtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionTitle(label: 'RESUMEN DEL PUNTO'),
          const SizedBox(height: AppInsets.sm),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(AppInsets.md),
              child: Column(
                children: [
                  _DetailRow(
                    label: 'Bodega total',
                    value: warehousePkg == null
                        ? warehouseText
                        : '$warehouseText ($warehousePkg)',
                    valueColor: item.warehouseStock.isPositive
                        ? custom.feedbackInfo
                        : colors.onSurfaceVariant,
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Venta total',
                    value: salesPkg == null
                        ? salesText
                        : '$salesText ($salesPkg)',
                    valueColor: item.salesStock.isPositive
                        ? custom.feedbackSuccess
                        : colors.onSurfaceVariant,
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Total en punto',
                    value: totalText,
                    emphasize: true,
                  ),
                ],
              ),
            ),
          ),
          if (hasVariantsSection) ...[
            const SizedBox(height: AppInsets.xl),
            Row(
              children: [
                const Expanded(
                  child: _SectionTitle(label: 'STOCK GENERAL (SIN VARIANTE)'),
                ),
                if (canAllocate)
                  TextButton.icon(
                    onPressed: () => widget.onAllocateToVariant(null),
                    icon: const Icon(Icons.call_split_rounded, size: 18),
                    label: const Text('Repartir'),
                  ),
              ],
            ),
            const SizedBox(height: AppInsets.xs),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(AppInsets.md),
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Bodega general',
                      value:
                          '${item.effectiveBaseWarehouseStock.format(allowDecimals: allow)} $unit',
                      valueColor: item.effectiveBaseWarehouseStock.isPositive
                          ? custom.feedbackInfo
                          : colors.onSurfaceVariant,
                    ),
                    const Divider(height: AppInsets.lg),
                    _DetailRow(
                      label: 'Venta general',
                      value:
                          '${item.effectiveBaseSalesStock.format(allowDecimals: allow)} $unit',
                      valueColor: item.effectiveBaseSalesStock.isPositive
                          ? custom.feedbackSuccess
                          : colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppInsets.lg),
            TrackByVariantCard(
              enabled: _trackStockByVariant,
              isBusy: _isToggling,
              onChanged: widget.onToggleTrackStockByVariant == null
                  ? null
                  : (v) => _setTrackStock(v),
            ),
            const SizedBox(height: AppInsets.lg),
            Row(
              children: [
                Expanded(
                  child: _SectionTitle(
                    label: 'DESGLOSE POR VARIANTES (${visibleVariants.length})',
                  ),
                ),
                if (widget.canOperate &&
                    item.hasVariantStock &&
                    widget.onConsolidateToGeneral != null)
                  TextButton.icon(
                    onPressed: _isToggling ? null : _handleConsolidateToGeneral,
                    icon: const Icon(Icons.call_merge_rounded, size: 18),
                    label: const Text('A General'),
                  ),
              ],
            ),
            const SizedBox(height: AppInsets.sm),
            if (visibleVariants.isEmpty)
              Card.outlined(
                child: Padding(
                  padding: const EdgeInsets.all(AppInsets.md),
                  child: Text(
                    'Sin variantes activas configuradas.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              Card.outlined(
                child: Column(
                  children: [
                    for (var i = 0; i < visibleVariants.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      VariantStockTile(
                        variant: visibleVariants[i],
                        balance: item.variantStocks[visibleVariants[i].id],
                        allowDecimals: allow,
                        baseUnit: unit,
                        canOperate: widget.canOperate,
                        canAllocate: canAllocate && visibleVariants[i].isActive,
                        onAllocate: () =>
                            widget.onAllocateToVariant(visibleVariants[i]),
                        onQuickMovement: (type) =>
                            _handleVariantMovement(type, visibleVariants[i]),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
      footer: widget.canOperate
          ? Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        widget.onQuickMovement(MovementType.purchase, null),
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: const Text('Comprar'),
                  ),
                ),
                const SizedBox(width: AppInsets.sm),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => widget.onQuickMovement(
                      MovementType.transferToSales,
                      null,
                    ),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: const Text('Surtir'),
                  ),
                ),
              ],
            )
          : null,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
