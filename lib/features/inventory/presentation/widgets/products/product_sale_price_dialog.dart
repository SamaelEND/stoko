import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../domain/entities/product.dart';

/// Acción independiente para editar o quitar el precio de venta por unidad base.
/// En móvil se presenta como bottom sheet y en escritorio como diálogo.
Future<bool?> showProductSalePriceDialog({
  required BuildContext context,
  required Product product,
  required Future<String?> Function(Money? salePrice) onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _ProductSalePriceDialog(product: product, onSave: onSave),
  );
}

class _ProductSalePriceDialog extends StatefulWidget {
  const _ProductSalePriceDialog({required this.product, required this.onSave});

  final Product product;
  final Future<String?> Function(Money? salePrice) onSave;

  @override
  State<_ProductSalePriceDialog> createState() =>
      _ProductSalePriceDialogState();
}

class _ProductSalePriceDialogState extends State<_ProductSalePriceDialog> {
  late final TextEditingController _priceController;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: widget.product.salePrice?.value.toStringAsFixed(2) ?? '',
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final raw = _priceController.text.trim();
    Money? parsed;
    if (raw.isNotEmpty) {
      try {
        parsed = Money.parse(raw);
      } on FormatException catch (error) {
        setState(() => _errorMessage = error.message);
        return;
      }
      if (parsed.isNegative) {
        setState(
          () => _errorMessage = 'El precio de venta no puede ser negativo.',
        );
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSave(parsed);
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
    final product = widget.product;
    return AppModalLayout(
      title: 'Precio de venta',
      subtitle: '${product.name} · ${product.baseUnit}',
      confirmText: 'Guardar precio',
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: TextFormField(
        controller: _priceController,
        autofocus: true,
        enabled: !_isSubmitting,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Precio por ${product.baseUnit}',
          hintText: 'Ej. 150.00',
          prefixText: '\$ ',
          helperText: 'Se sugiere al registrar ventas o devoluciones. Déjalo vacío para quitar el precio.',
          helperMaxLines: 2,
        ),
      ),
    );
  }
}
