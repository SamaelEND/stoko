import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../catalogs/domain/entities/person.dart';
import '../../../catalogs/domain/entities/product_package.dart';
import '../../../catalogs/domain/utils/product_sku_generator.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_zone.dart';
import '../../domain/repositories/inventory_repository.dart';
import 'quick_sale_person_section.dart';

/// Modal adaptativo (Dialog en escritorio, BottomSheet en móvil) para registrar
/// Compra, Surtir a Venta, Venta, Devolución de cliente o Uso interno.
Future<bool?> showQuickSaleSheet({
  required BuildContext context,
  required int servicePointId,
  required List<InventoryItem> items,
  required List<Person> people,
  required MovementType type,
  required Future<String?> Function(RegisterMovementRequest request) onSubmit,
  VoidCallback? onGoToPeople,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _QuickSaleSheet(
      servicePointId: servicePointId,
      items: items,
      people: people,
      type: type,
      onSubmit: onSubmit,
      onGoToPeople: onGoToPeople,
    ),
  );
}

class _QuickSaleSheet extends StatefulWidget {
  const _QuickSaleSheet({
    required this.servicePointId,
    required this.items,
    required this.people,
    required this.type,
    required this.onSubmit,
    this.onGoToPeople,
  });

  final int servicePointId;
  final List<InventoryItem> items;
  final List<Person> people;
  final MovementType type;
  final Future<String?> Function(RegisterMovementRequest request) onSubmit;
  final VoidCallback? onGoToPeople;

  @override
  State<_QuickSaleSheet> createState() => _QuickSaleSheetState();
}

class _QuickSaleSheetState extends State<_QuickSaleSheet> {
  final _productSearchController = TextEditingController();
  final _quantityController = TextEditingController();
  final _costController = TextEditingController();
  final _noteController = TextEditingController();

  InventoryItem? _selectedItem;
  ProductPackage? _selectedPackage;
  late StockZone _zone;
  int? _selectedPersonId;
  bool _assignInternalUseToPerson = false;
  bool _sendToWaste = false;
  bool _userEditedQuantity = false;
  bool _userEditedCost = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isSale => widget.type == MovementType.sale;
  bool get _isCustomerReturn => widget.type == MovementType.customerReturn;
  bool get _isInternalUse => widget.type == MovementType.internalUse;
  bool get _isPurchase => widget.type == MovementType.purchase;
  bool get _isTransfer => widget.type == MovementType.transferToSales;
  bool get _showsCost => _isSale || _isCustomerReturn || _isPurchase;
  bool get _usesSalePrice => _isSale || _isCustomerReturn;
  bool get _showsPerson => _isSale || _isCustomerReturn || _isInternalUse;
  bool get _canChooseZone => !_isTransfer && !_isCustomerReturn;

  void _syncSuggestedCost() {
    if (!_usesSalePrice || _userEditedCost) return;
    final salePrice = _selectedItem?.product.salePrice;
    if (salePrice == null) return;
    try {
      final qty = Quantity.parse(_quantityController.text);
      if (!qty.isPositive) {
        _costController.clear();
        return;
      }
      final total = Money(qty.value * salePrice.value);
      _costController.text = total.value.toStringAsFixed(2);
    } on FormatException {
      _costController.clear();
    }
  }

  @override
  void initState() {
    super.initState();
    _zone = _isPurchase ? StockZone.warehouse : StockZone.sales;
  }

  @override
  void dispose() {
    _productSearchController.dispose();
    _quantityController.dispose();
    _costController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String get _title => switch (widget.type) {
    MovementType.purchase => 'Registrar compra',
    MovementType.transferToSales => 'Surtir a Venta',
    MovementType.sale => 'Nueva venta',
    MovementType.customerReturn => 'Devolución de cliente',
    MovementType.internalUse => 'Registrar uso interno',
    _ => 'Registrar movimiento',
  };

  String get _subtitle => switch (widget.type) {
    MovementType.purchase =>
      'Busca un producto para registrar su entrada a Bodega o Venta.',
    MovementType.transferToSales =>
      'Busca un producto para surtir de Bodega hacia Venta.',
    MovementType.sale =>
      'Busca y elige el producto vendido para descontarlo del inventario.',
    MovementType.customerReturn => 'Registra un producto devuelto en la sesión actual eligiendo si regresa a stock o va a merma.',
    MovementType.internalUse =>
      'Busca el producto consumido internamente y asigna personal si aplica.',
    _ => 'Selecciona un producto y captura la cantidad.',
  };

  String get _submitLabel => switch (widget.type) {
    MovementType.purchase => 'Registrar compra',
    MovementType.transferToSales => 'Surtir a Venta',
    MovementType.sale => 'Registrar venta',
    MovementType.customerReturn => 'Registrar devolución',
    MovementType.internalUse => 'Registrar uso interno',
    _ => 'Guardar movimiento',
  };

  List<ProductPackage> get _packages =>
      _selectedItem?.product.effectivePackages ?? const [];

  String? _packageHelperText() {
    final pkg = _selectedPackage;
    final product = _selectedItem?.product;
    if (pkg == null || product == null) return null;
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
        if (_isTransfer) {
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
    final item = _selectedItem;
    if (item == null) {
      setState(() => _errorMessage = 'Selecciona un producto para continuar.');
      return;
    }

    late final Quantity qty;
    try {
      qty = Quantity.parse(_quantityController.text);
    } on FormatException catch (error) {
      setState(() => _errorMessage = error.message);
      return;
    }

    Money? totalCost;
    if (_showsCost && _costController.text.trim().isNotEmpty) {
      try {
        totalCost = Money.parse(_costController.text);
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

    final error = await widget.onSubmit(
      RegisterMovementRequest(
        servicePointId: widget.servicePointId,
        product: item.product,
        personId: effectivePersonId,
        type: widget.type,
        zone: _zone,
        inputQuantity: qty,
        usePackage: _selectedPackage != null,
        selectedPackage: _selectedPackage,
        sendToWaste: _isCustomerReturn ? _sendToWaste : false,
        totalCost: totalCost,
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
    final selectedProduct = _selectedItem?.product;
    final helperText = _packageHelperText();

    return AppModalLayout(
      title: _title,
      subtitle: _subtitle,
      errorMessage: _errorMessage,
      confirmText: _submitLabel,
      isSubmitting: _isSubmitting,
      onConfirm: _submit,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SmartDropdownField<InventoryItem>(
            label: 'Buscar por SKU o nombre',
            hintText: 'Ej. PULS-001, pulsera, agua...',
            controller: _productSearchController,
            enabled: !_isSubmitting,
            leadingIcon: const Icon(Icons.search_rounded),
            filterCallback: (entries, filter) {
              if (filter.trim().isEmpty) return entries;
              return entries
                  .where(
                    (entry) => ProductSkuGenerator.matchesSearchTokens(filter, [
                      entry.value.product.sku,
                      entry.value.product.name,
                      entry.value.categoryName,
                      entry.value.product.baseUnit,
                    ]),
                  )
                  .toList(growable: false);
            },
            onSelected: (item) => setState(() {
              _selectedItem = item;
              final pkgs = item?.product.effectivePackages ?? const [];
              _selectedPackage = (_isPurchase || _isTransfer) && pkgs.isNotEmpty
                  ? pkgs.first
                  : null;
              // En Nueva venta, prellena cantidad 1 por defecto al elegir producto.
              if (_isSale &&
                  item != null &&
                  (!_userEditedQuantity ||
                      _quantityController.text.trim().isEmpty)) {
                _quantityController.text = '1';
              }
              _userEditedCost = false;
              if (item?.product.salePrice == null && _usesSalePrice) {
                _costController.clear();
              } else {
                _syncSuggestedCost();
              }
              _errorMessage = null;
            }),
            entries: widget.items
                .map((item) {
                  final product = item.product;
                  final salesText = item.salesStock.format(
                    allowDecimals: product.allowDecimals,
                  );
                  final warehouseText = item.warehouseStock.format(
                    allowDecimals: product.allowDecimals,
                  );
                  final displayLabel = product.sku.isNotEmpty
                      ? '${product.sku} · ${product.name}'
                      : product.name;
                  return DropdownMenuEntry<InventoryItem>(
                    value: item,
                    label: displayLabel,
                    trailingIcon: Text(
                      'B: $warehouseText · V: $salesText ${product.baseUnit}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
          if (_selectedItem != null) ...[
            const SizedBox(height: AppInsets.sm),
            Text(
              'Disponible · Bodega: ${_selectedItem!.warehouseStock.format(allowDecimals: selectedProduct!.allowDecimals)} ${selectedProduct.baseUnit} · Venta: ${_selectedItem!.salesStock.format(allowDecimals: selectedProduct.allowDecimals)} ${selectedProduct.baseUnit}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if ((_isPurchase || _isTransfer) && _packages.isNotEmpty) ...[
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
                      pkg.formatLabel(
                        baseUnit: selectedProduct!.baseUnit,
                        allowDecimals: selectedProduct.allowDecimals,
                      ),
                    ),
                    selected: _selectedPackage == pkg,
                    onSelected: _isSubmitting
                        ? null
                        : (_) => setState(() => _selectedPackage = pkg),
                  ),
                ChoiceChip(
                  label: Text('Unidad (${selectedProduct!.baseUnit})'),
                  selected: _selectedPackage == null,
                  onSelected: _isSubmitting
                      ? null
                      : (_) => setState(() => _selectedPackage = null),
                ),
              ],
            ),
          ],
          if (_isCustomerReturn) ...[
            const SizedBox(height: AppInsets.md),
            QuickSaleReturnDestinationSection(
              sendToWaste: _sendToWaste,
              isSubmitting: _isSubmitting,
              onChanged: (value) => setState(() => _sendToWaste = value),
            ),
          ],
          if (_canChooseZone) ...[
            const SizedBox(height: AppInsets.md),
            SegmentedButton<StockZone>(
              segments: const [
                ButtonSegment(
                  value: StockZone.warehouse,
                  label: Text('Bodega'),
                ),
                ButtonSegment(value: StockZone.sales, label: Text('Venta')),
              ],
              selected: {_zone},
              onSelectionChanged: _isSubmitting
                  ? null
                  : (selection) => setState(() => _zone = selection.first),
            ),
          ],
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _quantityController,
            enabled: !_isSubmitting,
            onChanged: (_) {
              _userEditedQuantity = true;
              _syncSuggestedCost();
              if (_selectedPackage != null) setState(() {});
            },
            keyboardType: TextInputType.numberWithOptions(
              decimal:
                  _selectedPackage == null &&
                  (selectedProduct?.allowDecimals ?? true),
            ),
            decoration: InputDecoration(
              labelText: _selectedPackage != null
                  ? 'Cantidad en ${_selectedPackage!.name}'
                  : (selectedProduct == null
                        ? 'Cantidad'
                        : 'Cantidad en ${selectedProduct.baseUnit}'),
              hintText:
                  (_selectedPackage == null &&
                      (selectedProduct?.allowDecimals ?? false))
                  ? 'Ej. 1.5'
                  : 'Ej. 2',
              helperText: helperText,
              helperMaxLines: 2,
            ),
          ),
          if (_showsCost) ...[
            const SizedBox(height: AppInsets.md),
            TextField(
              controller: _costController,
              enabled: !_isSubmitting,
              onChanged: (_) => _userEditedCost = true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _isPurchase
                    ? 'Costo total de compra (opcional)'
                    : (_isCustomerReturn
                          ? 'Monto devuelto (opcional)'
                          : 'Monto total (opcional)'),
                hintText: 'Ej. 120.00',
                prefixText: '\$ ',
                helperText: _usesSalePrice && selectedProduct?.salePrice != null
                    ? 'Precio unitario: ${Formatters.formatMoney(selectedProduct!.salePrice!)} / ${selectedProduct.baseUnit} (editable)'
                    : null,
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
            enabled: !_isSubmitting,
            decoration: const InputDecoration(
              labelText: 'Nota breve (opcional)',
              hintText: 'Ej. Compra proveedor o movimiento rápido',
            ),
          ),
        ],
      ),
    );
  }
}
