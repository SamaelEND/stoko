import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/stock_zone.dart';
import '../../domain/repositories/inventory_repository.dart';

/// Hoja inferior de Conteo Físico rápido que calcula diferencia contra el sistema y genera AJUSTE o MERMA.
Future<bool?> showPhysicalCountBottomSheet({
  required BuildContext context,
  required int servicePointId,
  required InventoryItem item,
  required Future<({String? error, bool adjusted})> Function(
    PhysicalCountRequest request,
  )
  onSubmit,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _PhysicalCountSheet(
      servicePointId: servicePointId,
      item: item,
      onSubmit: onSubmit,
    ),
  );
}

class _PhysicalCountSheet extends StatefulWidget {
  const _PhysicalCountSheet({
    required this.servicePointId,
    required this.item,
    required this.onSubmit,
  });

  final int servicePointId;
  final InventoryItem item;
  final Future<({String? error, bool adjusted})> Function(
    PhysicalCountRequest request,
  )
  onSubmit;

  @override
  State<_PhysicalCountSheet> createState() => _PhysicalCountSheetState();
}

class _PhysicalCountSheetState extends State<_PhysicalCountSheet> {
  final _countController = TextEditingController();
  final _noteController = TextEditingController();

  StockZone _zone = StockZone.sales;
  bool _recordShortageAsWaste = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _countController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Quantity get _currentSystemStock => _zone == StockZone.warehouse
      ? widget.item.warehouseStock
      : widget.item.salesStock;

  Quantity? _computedDifference() {
    try {
      final counted = Quantity.parse(_countController.text);
      return counted - _currentSystemStock;
    } on FormatException {
      return null;
    }
  }

  Future<void> _submit() async {
    late final Quantity counted;
    try {
      counted = Quantity.parse(_countController.text);
    } on FormatException catch (error) {
      setState(() => _errorMessage = error.message);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await widget.onSubmit(
      PhysicalCountRequest(
        servicePointId: widget.servicePointId,
        product: widget.item.product,
        zone: _zone,
        countedQuantity: counted,
        recordShortageAsWaste: _recordShortageAsWaste,
        note: _noteController.text,
        createdAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    if (result.error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = result.error;
      });
      return;
    }
    Navigator.of(context).pop(result.adjusted);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.item.product;
    final diff = _computedDifference();
    final systemText = _currentSystemStock.format(
      allowDecimals: product.allowDecimals,
    );

    return AppModalLayout(
      title: 'Conteo físico',
      subtitle: '${product.name} · En sistema: $systemText ${product.baseUnit}',
      errorMessage: _errorMessage,
      confirmText: 'Aplicar conteo',
      isSubmitting: _isSubmitting,
      onConfirm: _submit,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _countController,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(
              decimal: product.allowDecimals,
            ),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Cantidad real contada (${product.baseUnit})',
              helperText: diff == null
                  ? null
                  : diff.isZero
                  ? 'Cuadra exacto con el sistema (sin ajuste).'
                  : diff.isPositive
                  ? 'Sobrante: +${diff.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}'
                  : 'Faltante: ${diff.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}',
            ),
          ),
          if (diff != null && diff.isNegative) ...[
            const SizedBox(height: AppInsets.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Registrar faltante como Merma'),
              subtitle: const Text(
                'Si lo desactivas se registrará como Ajuste negativo.',
              ),
              value: _recordShortageAsWaste,
              onChanged: _isSubmitting
                  ? null
                  : (v) => setState(() => _recordShortageAsWaste = v),
            ),
          ],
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
