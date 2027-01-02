import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../domain/entities/product_package.dart';
import '../../../domain/entities/product_variant.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/entities/movement_type.dart';
import '../../../domain/entities/stock_zone.dart';
import '../../../domain/repositories/inventory_repository.dart';
import 'inventory_variant_sections.dart';
import '../quick_sale_person_section.dart';

/// Hoja inferior rápida para registrar Compra, Surtir, Devolver, Venta, Uso interno, Merma o Ajuste.
/// Soporta múltiples presentaciones/empaques con equivalencia visible en unidad base.
Future<bool?> showMovementBottomSheet({
  required BuildContext context,
  required String servicePointId,
  required InventoryItem item,
  required MovementType type,
  required List<Person> people,
  required Future<String?> Function(RegisterMovementRequest request) onSubmit,
  Future<String?> Function(AllocateGeneralStockRequest request)?
  onAllocateFromGeneral,
  ProductVariant? initialVariant,
  VoidCallback? onGoToPeople,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _MovementBottomSheet(
      servicePointId: servicePointId,
      item: item,
      type: type,
      people: people,
      onSubmit: onSubmit,
      onAllocateFromGeneral: onAllocateFromGeneral,
      initialVariant: initialVariant,
      onGoToPeople: onGoToPeople,
    ),
  );
}

class _MovementBottomSheet extends StatefulWidget {
  const _MovementBottomSheet({
    required this.servicePointId,
    required this.item,
    required this.type,
    required this.people,
    required this.onSubmit,
    this.onAllocateFromGeneral,
    this.initialVariant,
    this.onGoToPeople,
  });

  final String servicePointId;
  final InventoryItem item;
  final MovementType type;
  final List<Person> people;
  final Future<String?> Function(RegisterMovementRequest request) onSubmit;
  final Future<String?> Function(AllocateGeneralStockRequest request)?
  onAllocateFromGeneral;
  final ProductVariant? initialVariant;
  final VoidCallback? onGoToPeople;

  @override
  State<_MovementBottomSheet> createState() => _MovementBottomSheetState();
}

class _MovementBottomSheetState extends State<_MovementBottomSheet> {
  final _quantityController = TextEditingController();
  final _costController = TextEditingController();
  final _noteController = TextEditingController();

  late StockZone _zone;
  ProductPackage? _selectedPackage;
  ProductVariant? _selectedVariant;
  bool _sourceFromGeneralWarehouse = false;
  bool _isPositiveAdjustment = true;
  bool _assignInternalUseToPerson = false;
  String? _selectedPersonId;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isInternalUse => widget.type == MovementType.internalUse;

  List<ProductPackage> get _packages => widget.item.product.effectivePackages;

  List<ProductVariant> get _variants => widget.item.product.activeVariants;

  @override
  void initState() {
    super.initState();
    _zone = switch (widget.type) {
      MovementType.purchase ||
      MovementType.returnToWarehouse => StockZone.warehouse,
      MovementType.transferToSales || MovementType.sale => StockZone.sales,
      _ => StockZone.sales,
    };
    if (_packages.isNotEmpty &&
        (widget.type == MovementType.purchase ||
            widget.type == MovementType.transferToSales)) {
      _selectedPackage = _packages.first;
    }
    if (widget.initialVariant != null) {
      _selectedVariant = widget.initialVariant;
    } else if (widget.type == MovementType.purchase) {
      // Las compras inician en stock general por defecto para repartirse después.
      _selectedVariant = null;
    } else if (_variants.isNotEmpty &&
        widget.item.product.trackStockByVariant &&
        !widget.item.effectiveBaseTotalStock.isPositive) {
      _selectedVariant = _variants.first;
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _costController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _canChooseZone =>
      widget.type != MovementType.transferToSales &&
      widget.type != MovementType.returnToWarehouse;

  bool get _showsCost =>
      widget.type == MovementType.purchase || widget.type == MovementType.sale;

  // Sin selector de personal en Compra ni en Merma.
  bool get _showsPerson =>
      widget.type == MovementType.sale ||
      widget.type == MovementType.internalUse;

  String get _title => switch (widget.type) {
    MovementType.purchase => 'Registrar compra',
    MovementType.transferToSales => 'Surtir a Venta',
    MovementType.returnToWarehouse => 'Devolver a Bodega',
    MovementType.sale => 'Venta rápida',
    MovementType.customerReturn => 'Devolución de cliente',
    MovementType.internalUse => 'Uso interno',
    MovementType.waste => 'Registrar merma',
    MovementType.adjustment => 'Ajuste manual',
    MovementType.initialInventory => 'Inventario inicial',
  };

  /// Muestra siempre la equivalencia de la presentación seleccionada y, si hay cantidad, el total en unidad base.
  String? _packageHelperText() {
    final pkg = _selectedPackage;
    if (pkg == null) return null;
    final product = widget.item.product;
    final unit = product.baseUnit;
    final perPkg = pkg.quantityPerPackage.format(
      allowDecimals: product.allowDecimals,
    );

    try {
      final parsed = Quantity.parse(_quantityController.text);
      if (parsed.isPositive) {
        final totalBase = Quantity(parsed.value * pkg.quantityPerPackage.value);
        final totalText = totalBase.format(
          allowDecimals: product.allowDecimals,
        );
        if (widget.type == MovementType.transferToSales) {
          return '1 ${pkg.name} = $perPkg $unit · Descuenta $totalText $unit de Bodega → Venta';
        }
        return '1 ${pkg.name} = $perPkg $unit · Total: $totalText $unit';
      }
    } on FormatException {
      // Sin cantidad válida todavía: muestra solo la equivalencia unitaria.
    }
    return '1 ${pkg.name} equivale a $perPkg $unit';
  }

  Future<void> _submit() async {
    late final Quantity qty;
    try {
      qty = Quantity.parse(_quantityController.text);
    } on FormatException catch (error) {
      setState(() => _errorMessage = error.message);
      return;
    }

    Money? cost;
    if (_showsCost && _costController.text.trim().isNotEmpty) {
      try {
        cost = Money.parse(_costController.text);
      } on FormatException catch (error) {
        setState(() => _errorMessage = error.message);
        return;
      }
    }

    if (_isInternalUse &&
        _assignInternalUseToPerson &&
        _selectedPersonId == null) {
      setState(
        () => _errorMessage =
            'Selecciona el personal que tomó el producto para continuar.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final effectivePersonId = _isInternalUse
        ? (_assignInternalUseToPerson ? _selectedPersonId : null)
        : (_showsPerson ? _selectedPersonId : null);

    final String? error;
    if (widget.type == MovementType.transferToSales &&
        _selectedVariant != null &&
        _sourceFromGeneralWarehouse &&
        widget.onAllocateFromGeneral != null) {
      error = await widget.onAllocateFromGeneral!(
        AllocateGeneralStockRequest(
          servicePointId: widget.servicePointId,
          product: widget.item.product,
          targetVariant: _selectedVariant!,
          sourceZone: StockZone.warehouse,
          destinationZone: StockZone.sales,
          quantity: qty,
          selectedPackage: _selectedPackage,
          note: _noteController.text,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      error = await widget.onSubmit(
        RegisterMovementRequest(
          servicePointId: widget.servicePointId,
          product: widget.item.product,
          variant: _selectedVariant,
          personId: effectivePersonId,
          type: widget.type,
          zone: _zone,
          inputQuantity: qty,
          usePackage: _selectedPackage != null,
          selectedPackage: _selectedPackage,
          isPositive: widget.type == MovementType.adjustment
              ? _isPositiveAdjustment
              : true,
          totalCost: cost,
          note: _noteController.text,
          createdAt: DateTime.now(),
        ),
      );
    }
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
    final helperText = _packageHelperText();

    // Muestra siempre el saldo propio de la variante elegida o del stock general
    // (nunca el total mezclado del producto).
    final warehouseShown = _selectedVariant == null
        ? widget.item.effectiveBaseWarehouseStock
        : widget.item.variantWarehouseStock(_selectedVariant!.id);
    final salesShown = _selectedVariant == null
        ? widget.item.effectiveBaseSalesStock
        : widget.item.variantSalesStock(_selectedVariant!.id);
    final scopeLabel = _selectedVariant?.label ?? 'General';
    final canSourceFromGeneral =
        widget.type == MovementType.transferToSales &&
        _selectedVariant != null &&
        widget.onAllocateFromGeneral != null &&
        widget.item.effectiveBaseWarehouseStock.isPositive;

    return AppModalLayout(
      title: _title,
      subtitle:
          '${product.name} ($scopeLabel) · Bodega: ${warehouseShown.format(allowDecimals: product.allowDecimals)} · Venta: ${salesShown.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}',
      errorMessage: _errorMessage,
      confirmText: _title,
      isSubmitting: _isSubmitting,
      onConfirm: _submit,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MovementVariantSelectors(
            variants: _variants,
            selectedVariant: _selectedVariant,
            isSubmitting: _isSubmitting,
            canSourceFromGeneral: canSourceFromGeneral,
            sourceFromGeneralWarehouse: _sourceFromGeneralWarehouse,
            variantWarehouseText: warehouseShown.format(
              allowDecimals: product.allowDecimals,
            ),
            generalWarehouseText: widget.item.effectiveBaseWarehouseStock
                .format(allowDecimals: product.allowDecimals),
            onSelectVariant: (v) => setState(() {
              _selectedVariant = v;
              _sourceFromGeneralWarehouse = false;
            }),
            onSelectSourceFromGeneral: (fromGeneral) =>
                setState(() => _sourceFromGeneralWarehouse = fromGeneral),
          ),
          if (_packages.isNotEmpty) ...[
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
                      pkg.formatLabel(
                        baseUnit: product.baseUnit,
                        allowDecimals: product.allowDecimals,
                      ),
                    ),
                    selected: _selectedPackage == pkg,
                    onSelected: _isSubmitting
                        ? null
                        : (_) => setState(() => _selectedPackage = pkg),
                  ),
                ChoiceChip(
                  label: Text('Unidad (${product.baseUnit})'),
                  selected: _selectedPackage == null,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _selectedPackage = null),
                ),
              ],
            ),
            const SizedBox(height: AppInsets.md),
          ],
          TextField(
            controller: _quantityController,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(
              decimal: product.allowDecimals || _selectedPackage != null,
            ),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: _selectedPackage != null
                  ? 'Cantidad en ${_selectedPackage!.name}'
                  : 'Cantidad en ${product.baseUnit}',
              helperText: helperText,
              helperMaxLines: 2,
            ),
          ),
          if (_canChooseZone) ...[
            const SizedBox(height: AppInsets.md),
            Wrap(
              spacing: AppInsets.sm,
              children: [
                ChoiceChip(
                  label: const Text('Bodega'),
                  selected: _zone == StockZone.warehouse,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _zone = StockZone.warehouse),
                ),
                ChoiceChip(
                  label: const Text('Venta'),
                  selected: _zone == StockZone.sales,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _zone = StockZone.sales),
                ),
              ],
            ),
          ],
          if (widget.type == MovementType.adjustment) ...[
            const SizedBox(height: AppInsets.md),
            Wrap(
              spacing: AppInsets.sm,
              children: [
                ChoiceChip(
                  label: const Text('Sumar (+)'),
                  selected: _isPositiveAdjustment,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _isPositiveAdjustment = true),
                ),
                ChoiceChip(
                  label: const Text('Restar (-)'),
                  selected: !_isPositiveAdjustment,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _isPositiveAdjustment = false),
                ),
              ],
            ),
          ],
          if (_showsCost) ...[
            const SizedBox(height: AppInsets.md),
            TextField(
              controller: _costController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Costo / Monto total (opcional)',
                prefixText: '\$ ',
              ),
            ),
          ],
          if (_showsPerson) ...[
            const SizedBox(height: AppInsets.md),
            QuickSalePersonSection(
              isInternalUse: _isInternalUse,
              assignToPerson: _assignInternalUseToPerson,
              people: widget.people,
              selectedPersonId: _selectedPersonId,
              isSubmitting: _isSubmitting,
              onAssignToPersonChanged: (assign) => setState(() {
                _assignInternalUseToPerson = assign;
                if (!assign) _selectedPersonId = null;
                _errorMessage = null;
              }),
              onPersonSelected: (value) => setState(() {
                _selectedPersonId = value;
                _errorMessage = null;
              }),
              onGoToPeople: widget.onGoToPeople == null
                  ? null
                  : () {
                      Navigator.of(context).pop(false);
                      widget.onGoToPeople!();
                    },
            ),
          ],
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: widget.type == MovementType.adjustment
                  ? 'Motivo del ajuste'
                  : 'Nota breve (opcional)',
            ),
          ),
        ],
      ),
    );
  }
}
