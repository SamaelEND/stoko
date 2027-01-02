import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../domain/entities/product_package.dart';
import '../../../domain/entities/product_variant.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/entities/stock_zone.dart';
import '../../../domain/repositories/inventory_repository.dart';

/// Diálogo para traspasar existencias generales (sin variante) hacia una
/// variante específica, eligiendo zona origen, zona destino y presentación (cajas/piezas).
Future<bool?> showAllocateVariantStockDialog({
  required BuildContext context,
  required String servicePointId,
  required InventoryItem item,
  ProductVariant? initialTargetVariant,
  required Future<String?> Function(AllocateGeneralStockRequest request)
  onSubmit,
}) {
  return showAppDialog<bool>(
    context: context,
    builder: (_) => _AllocateVariantStockDialog(
      servicePointId: servicePointId,
      item: item,
      initialTargetVariant: initialTargetVariant,
      onSubmit: onSubmit,
    ),
  );
}

class _AllocateVariantStockDialog extends StatefulWidget {
  const _AllocateVariantStockDialog({
    required this.servicePointId,
    required this.item,
    this.initialTargetVariant,
    required this.onSubmit,
  });

  final String servicePointId;
  final InventoryItem item;
  final ProductVariant? initialTargetVariant;
  final Future<String?> Function(AllocateGeneralStockRequest request) onSubmit;

  @override
  State<_AllocateVariantStockDialog> createState() =>
      _AllocateVariantStockDialogState();
}

class _AllocateVariantStockDialogState
    extends State<_AllocateVariantStockDialog> {
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late StockZone _sourceZone;
  late StockZone _destinationZone;
  ProductVariant? _selectedVariant;
  ProductPackage? _selectedPackage;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<ProductVariant> get _variants => widget.item.product.activeVariants;

  List<ProductPackage> get _packages => widget.item.product.effectivePackages;

  Quantity get _availableInSource => _sourceZone == StockZone.warehouse
      ? widget.item.effectiveBaseWarehouseStock
      : widget.item.effectiveBaseSalesStock;

  @override
  void initState() {
    super.initState();
    _sourceZone = widget.item.effectiveBaseWarehouseStock.isPositive
        ? StockZone.warehouse
        : StockZone.sales;
    _destinationZone = StockZone.sales;
    _selectedVariant =
        widget.initialTargetVariant ??
        (_variants.isNotEmpty ? _variants.first : null);
    if (_packages.isNotEmpty) {
      _selectedPackage = _packages.first;
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Quantity? _computedBaseQuantity() {
    final raw = _quantityController.text.trim();
    if (raw.isEmpty) return null;
    try {
      final qty = Quantity.parse(raw);
      if (!qty.isPositive) return null;
      if (_selectedPackage != null) {
        return Quantity(qty.value * _selectedPackage!.quantityPerPackage.value);
      }
      return qty;
    } on FormatException {
      return null;
    }
  }

  String _quantityHelperText() {
    final product = widget.item.product;
    final allow = product.allowDecimals;
    final availText = _availableInSource.format(allowDecimals: allow);
    final availPkg = widget.item.formatPackageEquivalent(_availableInSource);
    final availDisplay = availPkg == null
        ? '$availText ${product.baseUnit}'
        : '$availText ${product.baseUnit} ($availPkg)';

    final computed = _computedBaseQuantity();
    if (_selectedPackage != null && computed != null) {
      final equiv = computed.format(allowDecimals: allow);
      return 'Equivale a $equiv ${product.baseUnit} · Disponible general: $availDisplay';
    }
    return 'Disponible general: $availDisplay';
  }

  Future<void> _submit() async {
    final variant = _selectedVariant;
    if (variant == null) {
      setState(() => _errorMessage = 'Selecciona una variante destino.');
      return;
    }
    late final Quantity qty;
    try {
      qty = Quantity.parse(_quantityController.text);
    } on FormatException {
      setState(() => _errorMessage = 'Ingresa una cantidad válida.');
      return;
    }
    if (!qty.isPositive) {
      setState(() => _errorMessage = 'La cantidad debe ser mayor a cero.');
      return;
    }
    final baseQty = _selectedPackage != null
        ? Quantity(qty.value * _selectedPackage!.quantityPerPackage.value)
        : qty;
    if (!widget.item.product.allowDecimals && !baseQty.value.isInteger) {
      setState(
        () =>
            _errorMessage = '${widget.item.product.name} no permite decimales.',
      );
      return;
    }
    if (_availableInSource.compareTo(baseQty) < 0) {
      final zoneLabel = _sourceZone == StockZone.warehouse ? 'Bodega' : 'Venta';
      final availText = _availableInSource.format(
        allowDecimals: widget.item.product.allowDecimals,
      );
      setState(
        () => _errorMessage =
            'Stock general insuficiente en $zoneLabel (disponible: $availText ${widget.item.product.baseUnit}).',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSubmit(
      AllocateGeneralStockRequest(
        servicePointId: widget.servicePointId,
        product: widget.item.product,
        targetVariant: variant,
        sourceZone: _sourceZone,
        destinationZone: _destinationZone,
        quantity: qty,
        selectedPackage: _selectedPackage,
        note: _noteController.text,
        createdAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = widget.item.product;
    final allow = product.allowDecimals;
    final unit = product.baseUnit;
    final baseW = widget.item.effectiveBaseWarehouseStock.format(
      allowDecimals: allow,
    );
    final baseS = widget.item.effectiveBaseSalesStock.format(
      allowDecimals: allow,
    );

    return AppDialog(
      title: 'Repartir a variante',
      confirmText: 'Traspasar',
      maxWidth: AppLayout.compactMaxWidth,
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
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
          const SizedBox(height: AppInsets.xs),
          Text(
            'General — Bodega: $baseW $unit · Venta: $baseS $unit',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppInsets.md),
          Text(
            'Tomar de (stock general)',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.sm,
            children: [
              ChoiceChip(
                label: Text('Bodega ($baseW)'),
                selected: _sourceZone == StockZone.warehouse,
                onSelected: _isSubmitting
                    ? null
                    : (_) => setState(() {
                        _sourceZone = StockZone.warehouse;
                        _errorMessage = null;
                      }),
              ),
              ChoiceChip(
                label: Text('Venta ($baseS)'),
                selected: _sourceZone == StockZone.sales,
                onSelected: _isSubmitting
                    ? null
                    : (_) => setState(() {
                        _sourceZone = StockZone.sales;
                        _errorMessage = null;
                      }),
              ),
            ],
          ),
          const SizedBox(height: AppInsets.md),
          Text(
            'Variante destino',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.sm,
            runSpacing: AppInsets.xs,
            children: [
              for (final variant in _variants)
                ChoiceChip(
                  label: Text(
                    '${variant.label} (${(widget.item.variantStocks[variant.id]?.totalStock ?? Quantity.zero).format(allowDecimals: allow)})',
                  ),
                  selected: _selectedVariant?.id == variant.id,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _selectedVariant = variant),
                ),
            ],
          ),
          const SizedBox(height: AppInsets.md),
          Text(
            'Enviar a zona',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          Wrap(
            spacing: AppInsets.sm,
            children: [
              ChoiceChip(
                label: const Text('Bodega'),
                selected: _destinationZone == StockZone.warehouse,
                onSelected: _isSubmitting
                    ? null
                    : (_) => setState(
                        () => _destinationZone = StockZone.warehouse,
                      ),
              ),
              ChoiceChip(
                label: const Text('Venta'),
                selected: _destinationZone == StockZone.sales,
                onSelected: _isSubmitting
                    ? null
                    : (_) => setState(() => _destinationZone = StockZone.sales),
              ),
            ],
          ),
          if (_packages.isNotEmpty) ...[
            const SizedBox(height: AppInsets.md),
            Text(
              'Presentación',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppInsets.xs),
            Wrap(
              spacing: AppInsets.sm,
              runSpacing: AppInsets.xs,
              children: [
                for (final pkg in _packages)
                  ChoiceChip(
                    label: Text(
                      pkg.formatLabel(baseUnit: unit, allowDecimals: allow),
                    ),
                    selected: _selectedPackage == pkg,
                    onSelected: _isSubmitting
                        ? null
                        : (_) => setState(() => _selectedPackage = pkg),
                  ),
                ChoiceChip(
                  label: Text('Unidad ($unit)'),
                  selected: _selectedPackage == null,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _selectedPackage = null),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _quantityController,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(
              decimal: allow || _selectedPackage != null,
            ),
            onChanged: (_) => setState(() => _errorMessage = null),
            decoration: InputDecoration(
              labelText: _selectedPackage != null
                  ? 'Cantidad en ${_selectedPackage!.name}'
                  : 'Cantidad en $unit',
              helperText: _quantityHelperText(),
              helperMaxLines: 2,
            ),
          ),
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Nota breve (opcional)',
            ),
          ),
        ],
      ),
    );
  }
}
