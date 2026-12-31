import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_package.dart';
import '../../domain/utils/product_sku_generator.dart';

const List<String> _commonBaseUnits = ['pza', 'kg', 'lt', 'paq', 'bolsa'];

/// Payload de captura del formulario de producto (incluye múltiples presentaciones/empaques).
final class ProductFormPayload {
  const ProductFormPayload({
    required this.categoryId,
    required this.sku,
    required this.name,
    required this.baseUnit,
    required this.allowDecimals,
    this.packages = const [],
    required this.isActive,
  });

  final int categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final List<ProductPackage> packages;
  final bool isActive;
}

/// Formulario adaptativo para crear o editar un producto reutilizable con 0, 1 o más presentaciones.
Future<bool?> showProductFormDialog({
  required BuildContext context,
  required List<Category> categories,
  Product? initialProduct,
  List<String> existingSkus = const [],
  required Future<String?> Function(ProductFormPayload payload) onSave,
}) {
  return showAppDialog<bool>(
    context: context,
    fullScreenOnMobile: true,
    builder: (_) => _ProductFormDialog(
      categories: categories,
      initialProduct: initialProduct,
      existingSkus: existingSkus,
      onSave: onSave,
    ),
  );
}

class _PackageDraft {
  _PackageDraft({String name = '', String quantity = ''})
    : nameController = TextEditingController(text: name),
      qtyController = TextEditingController(text: quantity);

  final TextEditingController nameController;
  final TextEditingController qtyController;

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
  }
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({
    required this.categories,
    this.initialProduct,
    required this.existingSkus,
    required this.onSave,
  });

  final List<Category> categories;
  final Product? initialProduct;
  final List<String> existingSkus;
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
  final List<_PackageDraft> _packageDrafts = [];

  int? _selectedCategoryId;
  late bool _allowDecimals;
  late bool _usePackages;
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
    _selectedCategoryId =
        initial?.categoryId ?? widget.categories.firstOrNull?.id;

    final initialPackages = initial?.effectivePackages ?? const [];
    _usePackages = initialPackages.isNotEmpty;
    for (final pkg in initialPackages) {
      _packageDrafts.add(
        _PackageDraft(
          name: pkg.name,
          quantity: pkg.quantityPerPackage.format(
            allowDecimals: _allowDecimals,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _baseUnitController.dispose();
    for (final draft in _packageDrafts) {
      draft.dispose();
    }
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

  void _addPackageDraft() =>
      setState(() => _packageDrafts.add(_PackageDraft()));

  void _removePackageDraft(int index) {
    setState(() {
      final removed = _packageDrafts.removeAt(index);
      removed.dispose();
      if (_packageDrafts.isEmpty) {
        _usePackages = false;
      }
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryId == null) {
      setState(() => _errorMessage = 'Selecciona una categoría.');
      return;
    }

    final parsedPackages = <ProductPackage>[];
    if (_usePackages) {
      for (final draft in _packageDrafts) {
        final name = draft.nameController.text.trim();
        if (name.isEmpty) {
          setState(
            () => _errorMessage =
                'Ingresa el nombre de cada presentación (ej. Caja).',
          );
          return;
        }
        try {
          final qty = Quantity.parse(draft.qtyController.text);
          parsedPackages.add(
            ProductPackage(name: name, quantityPerPackage: qty),
          );
        } on FormatException catch (error) {
          setState(() => _errorMessage = error.message);
          return;
        }
      }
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
        packages: parsedPackages,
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
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: _onNameChanged,
              decoration: const InputDecoration(
                labelText: 'Nombre del producto',
                hintText: 'Ej. Coca-Cola 600ml, Pan, Tortillas',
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
                hintText: 'Ej. COCA-001, PAN-002',
                helperText:
                    'Se genera con 1–4 letras + consecutivo (puedes editarlo).',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'El SKU es obligatorio.'
                  : null,
            ),
            const SizedBox(height: AppInsets.lg),
            SmartDropdownField<int>(
              label: 'Categoría',
              hintText: 'Selecciona o busca una categoría',
              initialValue: _selectedCategoryId,
              enabled: !_isSubmitting,
              entries: widget.categories
                  .map(
                    (category) => DropdownMenuEntry<int>(
                      value: category.id,
                      label: category.isActive
                          ? category.name
                          : '${category.name} (inactiva)',
                    ),
                  )
                  .toList(growable: false),
              onSelected: (value) =>
                  setState(() => _selectedCategoryId = value),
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
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Maneja empaques / presentaciones'),
              subtitle: const Text(
                'Agrega una o más presentaciones (ej. Caja de 24, Caja de 12).',
              ),
              value: _usePackages,
              onChanged: _isSubmitting
                  ? null
                  : (value) => setState(() {
                      _usePackages = value;
                      if (value && _packageDrafts.isEmpty) {
                        _packageDrafts.add(_PackageDraft());
                      }
                    }),
            ),
            if (_usePackages) ...[
              const SizedBox(height: AppInsets.sm),
              for (var i = 0; i < _packageDrafts.length; i++)
                _buildPackageDraftCard(context, i),
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _addPackageDraft,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Agregar otra presentación'),
              ),
            ],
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

  Widget _buildPackageDraftCard(BuildContext context, int index) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final draft = _packageDrafts[index];
    final pkgName = draft.nameController.text.trim();
    final rawQty = draft.qtyController.text.trim();
    final unit = _baseUnitController.text.trim();
    final preview = (pkgName.isNotEmpty && rawQty.isNotEmpty)
        ? '$pkgName ($rawQty${unit.isNotEmpty ? ' $unit' : ''})'
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppInsets.md),
      child: Container(
        padding: const EdgeInsets.all(AppInsets.md),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppInsets.sm,
                    runSpacing: AppInsets.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Presentación ${index + 1}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (preview != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppInsets.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: custom.feedbackInfoBg,
                            borderRadius: BorderRadius.circular(AppRadii.chip),
                          ),
                          child: Text(
                            preview,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: custom.feedbackInfo,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Quitar presentación',
                  onPressed: _isSubmitting
                      ? null
                      : () => _removePackageDraft(index),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppInsets.xs),
            TextFormField(
              controller: draft.nameController,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Nombre del empaque',
                hintText: 'Ej. Caja, Reja, Paquete',
              ),
              validator: (value) =>
                  _usePackages && (value == null || value.trim().isEmpty)
                  ? 'Ingresa el nombre del empaque.'
                  : null,
            ),
            const SizedBox(height: AppInsets.md),
            TextFormField(
              controller: draft.qtyController,
              keyboardType: TextInputType.numberWithOptions(
                decimal: _allowDecimals,
              ),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Cantidad por empaque',
                hintText: _allowDecimals ? 'Ej. 2.5' : 'Ej. 24',
                suffixText: unit,
              ),
              validator: (value) =>
                  _usePackages && (value == null || value.trim().isEmpty)
                  ? 'Ingresa cuántas unidades trae.'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
