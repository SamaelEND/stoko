import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../reports/domain/entities/movement_log_entry.dart';

/// Resultado del modal de anulación de venta (cantidad parcial/total, destino y motivo).
typedef VoidSalePayload = ({
  Quantity quantity,
  String reason,
  bool sendToWaste,
});

/// Modal adaptativo ([showAppBottomSheet]: BottomSheet en móvil, Dialog en escritorio)
/// para anular total o parcialmente una venta, eligiendo `1`, `2`, `3`... hasta la cantidad vendida.
Future<VoidSalePayload?> showVoidSaleReasonDialog(
  BuildContext context,
  MovementLogEntry entry,
) {
  return showAppBottomSheet<VoidSalePayload>(
    context: context,
    builder: (_) => _VoidSaleSheet(entry: entry),
  );
}

class _VoidSaleSheet extends StatefulWidget {
  const _VoidSaleSheet({required this.entry});

  final MovementLogEntry entry;

  @override
  State<_VoidSaleSheet> createState() => _VoidSaleSheetState();
}

class _VoidSaleSheetState extends State<_VoidSaleSheet> {
  late final TextEditingController _quantityController;
  final _reasonController = TextEditingController();
  bool _sendToWaste = false;
  String? _quantityError;
  String? _reasonError;

  Quantity get _soldQuantity => widget.entry.movement.quantity;
  bool get _allowDecimals => widget.entry.product.allowDecimals;
  String get _unit => widget.entry.product.baseUnit;

  int get _maxWholeUnits =>
      _allowDecimals ? 0 : _soldQuantity.value.toBigInt().toInt();

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: _soldQuantity.format(allowDecimals: _allowDecimals),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Quantity? get _parsedQuantity {
    final raw = _quantityController.text.trim();
    if (raw.isEmpty) return null;
    try {
      return Quantity.parse(raw);
    } catch (_) {
      return null;
    }
  }

  void _selectQuantity(Quantity qty) {
    setState(() {
      _quantityController.text = qty.format(allowDecimals: _allowDecimals);
      _quantityError = null;
    });
  }

  Future<void> _submit() async {
    final qty = _parsedQuantity;
    String? qtyError;
    if (qty == null || !qty.isPositive) {
      qtyError = 'Ingresa una cantidad mayor a cero.';
    } else if (!_allowDecimals && !qty.value.isInteger) {
      qtyError = 'Este producto solo admite cantidades enteras.';
    } else if (qty.compareTo(_soldQuantity) > 0) {
      final maxText = _soldQuantity.format(allowDecimals: _allowDecimals);
      qtyError = 'Máximo anulable: $maxText $_unit.';
    }

    final reason = _reasonController.text.trim();
    final reasonError = reason.isEmpty
        ? 'Escribe el motivo de la anulación.'
        : null;

    if (qtyError != null || reasonError != null) {
      setState(() {
        _quantityError = qtyError;
        _reasonError = reasonError;
      });
      return;
    }

    final qtyText = qty!.format(allowDecimals: _allowDecimals);
    final destText = _sendToWaste
        ? 'se registrará como merma (no regresa al stock disponible)'
        : 'regresará al stock disponible';
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Confirmar anulación',
      message:
          '¿Anular $qtyText $_unit de "${widget.entry.product.name}"? El producto $destText.\n\nMotivo: $reason',
      confirmLabel: 'Confirmar anulación',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    Navigator.of(context)
        .pop((quantity: qty, reason: reason, sendToWaste: _sendToWaste));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = widget.entry.product;
    final soldText = _soldQuantity.format(allowDecimals: _allowDecimals);
    final parsed = _parsedQuantity;
    final isValidPartial =
        parsed != null &&
        parsed.isPositive &&
        parsed.compareTo(_soldQuantity) < 0;
    final remaining = isValidPartial ? (_soldQuantity - parsed) : Quantity.zero;

    final showWholeChips = !_allowDecimals && _maxWholeUnits > 1;
    final chipCount = showWholeChips ? math.min(_maxWholeUnits, 5) : 0;

    return AppModalLayout(
      title: 'Anular venta',
      subtitle: 'Venta actual: $soldText $_unit de "${product.name}"',
      confirmText: isValidPartial ? 'Anular parcial' : 'Anular venta',
      isDestructive: true,
      onConfirm: _submit,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showWholeChips) ...[
            Text(
              'Cantidad a anular (máx. $soldText $_unit)',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppInsets.xs),
            Wrap(
              spacing: AppInsets.xs,
              runSpacing: AppInsets.xs,
              children: [
                for (var n = 1; n <= chipCount; n++)
                  ChoiceChip(
                    label: Text('$n'),
                    selected: parsed == Quantity.fromInt(n),
                    onSelected: (_) => _selectQuantity(Quantity.fromInt(n)),
                  ),
                if (_maxWholeUnits > chipCount)
                  ChoiceChip(
                    label: Text('Todo ($soldText)'),
                    selected: parsed == _soldQuantity,
                    onSelected: (_) => _selectQuantity(_soldQuantity),
                  ),
              ],
            ),
            const SizedBox(height: AppInsets.sm),
          ],
          if (_allowDecimals || _maxWholeUnits > 1) ...[
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.numberWithOptions(
                decimal: _allowDecimals,
              ),
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Cantidad a anular ($_unit)',
                helperText: isValidPartial
                    ? 'Quedarán ${remaining.format(allowDecimals: _allowDecimals)} $_unit vigentes en la venta.'
                    : 'Se revertirá la venta completa ($soldText $_unit).',
                errorText: _quantityError,
              ),
              onChanged: (_) => setState(() => _quantityError = null),
            ),
            const SizedBox(height: AppInsets.md),
          ] else ...[
            Text(
              _sendToWaste
                  ? 'Se anulará la venta de $soldText $_unit y se registrará como merma.'
                  : 'Se revertirá el descuento de $soldText $_unit al stock.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppInsets.md),
          ],
          Text(
            'Destino del producto',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: false,
                icon: Icon(Icons.inventory_2_outlined, size: 18),
                label: Text('Regresar a stock'),
              ),
              ButtonSegment<bool>(
                value: true,
                icon: Icon(Icons.delete_outline_rounded, size: 18),
                label: Text('Mandar a merma'),
              ),
            ],
            selected: {_sendToWaste},
            onSelectionChanged: (selection) =>
                setState(() => _sendToWaste = selection.first),
          ),
          const SizedBox(height: AppInsets.md),
          TextField(
            controller: _reasonController,
            autofocus: !showWholeChips && !_allowDecimals,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Razón de anulación',
              hintText: 'Ej. Error de captura o devolución',
              errorText: _reasonError,
            ),
            onChanged: (_) {
              if (_reasonError != null) {
                setState(() => _reasonError = null);
              }
            },
          ),
        ],
      ),
    );
  }
}
