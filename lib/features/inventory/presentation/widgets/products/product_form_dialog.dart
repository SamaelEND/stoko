import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/utils/product_sku_generator.dart';

const List<String> _commonBaseUnits = ['pza', 'kg', 'lt', 'paq', 'bolsa'];

/// Payload de captura del formulario de identidad de producto.
final class ProductFormPayload {
  const ProductFormPayload({
    required this.categoryId,
    required this.sku,
    required this.name,
    required this.baseUnit,
    required this.allowDecimals,
    required this.isActive,
  });

  final String categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final bool isActive;
}

/// Formulario adaptativo para crear o editar un producto (precio y presentaciones
/// se gestionan en acciones independientes).
Future<bool?> showProductFormDialog({
  required BuildContext context,
  required List<Category> categories,
  Product? initialProduct,
  String? initialCategoryId,
  List<String> existingSkus = const [],
  void Function(String categoryId)? onCategorySelected,
  required Future<String?> Function(ProductFormPayload payload) onSave,
}) {
  return showAppDialog<bool>(
    context: context,
    fullScreenOnMobile: true,
    builder: (_) => _ProductFormDialog(
      categories: categories,
      initialProduct: initialProduct,
      initialCategoryId: initialCategoryId,
      existingSkus: existingSkus,
      onCategorySelected: onCategorySelected,
      onSave: onSave,
    ),
  );
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({
    required this.categories,
    this.initialProduct,
    this.initialCategoryId,
    required this.existingSkus,
    this.onCategorySelected,
    required this.onSave,
  });

  final List<Category> categories;
  final Product? initialProduct;
  final String? initialCategoryId;
  final List<String> existingSkus;
  final void Function(String categoryId)? onCategorySelected;
  final Future<String?> Function(ProductFormPayload payload) onSave;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _baseUnitController;
  late final int _sequenceNumber;

  String? _selectedCategoryId;
  late bool _allowDecimals;
  late bool _isActive;
  bool _userEditedSku = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialProduct != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProduct;
    _sequenceNumber = ProductSkuGenerator.nextGlobalSequence(
      widget.existingSkus,
    );
    _nameController = TextEditingController(text: initial?.name ?? '');
    _skuController = TextEditingController(
      text: initial?.sku ?? ProductSkuGenerator.formatSequence(_sequenceNumber),
    );
    _baseUnitController = TextEditingController(
      text: initial?.baseUnit ?? 'pza',
    );
    _allowDecimals = initial?.allowDecimals ?? false;
    _isActive = initial?.isActive ?? true;
    final preferredCategoryId = widget.initialCategoryId;
    _selectedCategoryId =
        initial?.categoryId ??
        (widget.categories.any((c) => c.id == preferredCategoryId)
            ? preferredCategoryId
            : widget.categories.firstOrNull?.id);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _baseUnitController.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    if (_isEditing || _userEditedSku) return;
    final suggestion = ProductSkuGenerator.suggestSku(
      productName: value,
      sequenceNumber: _sequenceNumber,
      existingSkus: widget.existingSkus,
    );
    _skuController.value = TextEditingValue(
      text: suggestion.sku,
      selection: TextSelection.collapsed(offset: suggestion.sku.length),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryId == null) {
      setState(() => _errorMessage = 'Selecciona una categoría.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final error = await widget.onSave(
      ProductFormPayload(
        categoryId: _selectedCategoryId!,
        sku: _skuController.text,
        name: _nameController.text,
        baseUnit: _baseUnitController.text,
        allowDecimals: _allowDecimals,
        isActive: _isActive,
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
    widget.onCategorySelected?.call(_selectedCategoryId!);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppDialog(
      title: _isEditing ? 'Editar producto' : 'Nuevo producto',
      confirmText: _isEditing ? 'Guardar cambios' : 'Crear producto',
      maxWidth: AppLayout.compactMaxWidth,
      fullScreenOnMobile: true,
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: _onNameChanged,
              decoration: const InputDecoration(
                labelText: 'Nombre del producto',
                hintText: 'Ej. Pulsera Dorada, Agua 600ml, Playera M',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Ingresa el nombre del producto.'
                  : null,
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _skuController,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _userEditedSku = true,
              decoration: const InputDecoration(
                labelText: 'SKU',
                hintText: 'Ej. GOR-PLA-001, PUL-DOR-002',
                helperText: 'Se genera con hasta 3 letras por palabra (máx. 3) + consecutivo.',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'El SKU es obligatorio.'
                  : null,
            ),
            const SizedBox(height: AppInsets.lg),
            SmartDropdownField<String>(
              label: 'Categoría',
              hintText: 'Selecciona o busca una categoría',
              initialValue: _selectedCategoryId,
              enabled: !_isSubmitting,
              entries: widget.categories
                  .map(
                    (category) => DropdownMenuEntry<String>(
                      value: category.id,
                      label: category.isActive
                          ? category.name
                          : '${category.name} (inactiva)',
                    ),
                  )
                  .toList(growable: false),
              onSelected: (value) {
                setState(() => _selectedCategoryId = value);
                if (value != null) {
                  widget.onCategorySelected?.call(value);
                }
              },
              validator: (_) => _selectedCategoryId == null
                  ? 'Selecciona una categoría.'
                  : null,
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _baseUnitController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Unidad base',
                hintText: 'Ej. pza, kg, lt',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Ingresa la unidad base.'
                  : null,
            ),
            const SizedBox(height: AppInsets.sm),
            Wrap(
              spacing: AppInsets.sm,
              runSpacing: AppInsets.xs,
              children: _commonBaseUnits
                  .map(
                    (unit) => ChoiceChip(
                      label: Text(unit),
                      selected: _baseUnitController.text.trim() == unit,
                      onSelected: _isSubmitting
                          ? null
                          : (_) => setState(() {
                              _baseUnitController.text = unit;
                              if (unit == 'kg' || unit == 'lt') {
                                _allowDecimals = true;
                              }
                            }),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppInsets.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Permite decimales'),
              subtitle: const Text(
                'Actívalo para productos a granel como kilos o litros.',
              ),
              value: _allowDecimals,
              onChanged: _isSubmitting
                  ? null
                  : (value) => setState(() => _allowDecimals = value),
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppInsets.md),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Producto activo'),
                subtitle: Text(
                  'Los productos inactivos se conservan en historial.',
                  style: theme.textTheme.bodySmall,
                ),
                value: _isActive,
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _isActive = value),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
