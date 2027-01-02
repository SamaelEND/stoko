import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/variant_attribute.dart';
import '../../../domain/repositories/variants_repository.dart';
import '../../../domain/utils/product_sku_generator.dart';

/// Hoja adaptativa para configurar las variantes de un producto y si controla
/// existencias de forma independiente por variante.
Future<bool?> showProductVariantsSheet({
  required BuildContext context,
  required Product product,
  required List<VariantAttribute> catalogAttributes,
  required List<String> existingVariantSkus,
  required Future<String?> Function(SaveProductVariantsParams params) onSave,
  VoidCallback? onManageVariants,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _ProductVariantsSheet(
      product: product,
      catalogAttributes: catalogAttributes,
      existingVariantSkus: existingVariantSkus,
      onSave: onSave,
      onManageVariants: onManageVariants,
    ),
  );
}

class _VariantDraft {
  _VariantDraft({
    this.id,
    required this.sku,
    required this.label,
    this.salePrice,
    this.isActive = true,
    this.attributeValueIds = const [],
  });

  final String? id;
  final String sku;
  final String label;
  final Money? salePrice;
  bool isActive;
  final List<String> attributeValueIds;
}

class _ProductVariantsSheet extends StatefulWidget {
  const _ProductVariantsSheet({
    required this.product,
    required this.catalogAttributes,
    required this.existingVariantSkus,
    required this.onSave,
    this.onManageVariants,
  });

  final Product product;
  final List<VariantAttribute> catalogAttributes;
  final List<String> existingVariantSkus;
  final Future<String?> Function(SaveProductVariantsParams params) onSave;
  final VoidCallback? onManageVariants;

  @override
  State<_ProductVariantsSheet> createState() => _ProductVariantsSheetState();
}

class _ProductVariantsSheetState extends State<_ProductVariantsSheet> {
  final List<_VariantDraft> _drafts = [];
  final Map<String, VariantAttributeValue> _selectedByAttribute = {};
  final Set<String> _optionalAttributeIds = {};
  final TextEditingController _labelController = TextEditingController();
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  late bool _trackStockByVariant;
  bool _userEditedSku = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _trackStockByVariant = widget.product.trackStockByVariant;
    _optionalAttributeIds.addAll(widget.product.optionalAttributeIds);
    for (final variant in widget.product.variants) {
      _drafts.add(
        _VariantDraft(
          id: variant.id,
          sku: variant.sku,
          label: variant.label,
          salePrice: variant.salePrice,
          isActive: variant.isActive,
          attributeValueIds: variant.attributeValues
              .map((v) => v.id)
              .toList(growable: false),
        ),
      );
    }
    _refreshSuggestedSku();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  List<String> get _allTakenSkus => [
    ...widget.existingVariantSkus,
    for (final d in _drafts) d.sku,
  ];

  void _refreshSuggestedSku() {
    if (_userEditedSku) return;
    final label = _labelController.text.trim();
    final seedName = label.isEmpty
        ? widget.product.name
        : '${widget.product.name} $label';
    final seq = ProductSkuGenerator.nextGlobalSequence(_allTakenSkus);
    final suggestion = ProductSkuGenerator.suggestSku(
      productName: seedName,
      sequenceNumber: seq,
      existingSkus: _allTakenSkus,
    );
    _skuController.text = suggestion.sku;
  }

  void _toggleAttributeValue(VariantAttributeValue value) {
    setState(() {
      if (_selectedByAttribute[value.attributeId]?.id == value.id) {
        _selectedByAttribute.remove(value.attributeId);
      } else {
        _selectedByAttribute[value.attributeId] = value;
      }
      final ordered = widget.catalogAttributes
          .map((a) => _selectedByAttribute[a.id])
          .whereType<VariantAttributeValue>()
          .toList(growable: false);
      _labelController.text = ordered.map((v) => v.name).join(' · ');
      _userEditedSku = false;
      _refreshSuggestedSku();
    });
  }

  bool _addDraft() {
    final label = _labelController.text.trim();
    final sku = ProductSkuGenerator.normalize(_skuController.text);
    if (label.isEmpty) {
      setState(
        () => _errorMessage = 'Selecciona al menos un atributo o escribe el nombre de la variante.',
      );
      return false;
    }
    if (sku.isEmpty) {
      setState(() => _errorMessage = 'El SKU de la variante es obligatorio.');
      return false;
    }
    Money? parsedPrice;
    final rawPrice = _priceController.text.trim();
    if (rawPrice.isNotEmpty) {
      try {
        parsedPrice = Money.parse(rawPrice);
        if (parsedPrice.isNegative) {
          setState(
            () => _errorMessage = 'El precio de venta no puede ser negativo.',
          );
          return false;
        }
      } on FormatException {
        setState(() => _errorMessage = 'Ingresa un precio válido.');
        return false;
      }
    }

    setState(() {
      _errorMessage = null;
      _drafts.add(
        _VariantDraft(
          sku: sku,
          label: label,
          salePrice: parsedPrice,
          attributeValueIds: _selectedByAttribute.values
              .map((v) => v.id)
              .toList(growable: false),
        ),
      );
      _selectedByAttribute.clear();
      _labelController.clear();
      _priceController.clear();
      _userEditedSku = false;
      _refreshSuggestedSku();
    });
    return true;
  }

  Future<void> _save() async {
    if (_labelController.text.trim().isNotEmpty ||
        _selectedByAttribute.isNotEmpty) {
      if (!_addDraft()) return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSave(
      SaveProductVariantsParams(
        productId: widget.product.id,
        trackStockByVariant: _drafts.isNotEmpty && _trackStockByVariant,
        optionalAttributeIds: _optionalAttributeIds.toList(growable: false),
        variants: _drafts
            .map(
              (d) => SaveProductVariantItem(
                id: d.id,
                sku: d.sku,
                label: d.label,
                salePrice: d.salePrice,
                isActive: d.isActive,
                attributeValueIds: d.attributeValueIds,
              ),
            )
            .toList(growable: false),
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
    final activeAttributes = widget.catalogAttributes
        .where((a) => a.isActive && a.activeValues.isNotEmpty)
        .toList(growable: false);

    return AppModalLayout(
      title: 'Variantes',
      subtitle: widget.product.name,
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      confirmText: 'Guardar variantes',
      onConfirm: _save,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Controlar existencias por variante'),
            subtitle: const Text(
              'Activo: cada variante lleva su propio stock. Inactivo: comparte el stock del producto y la variante se elige en venta.',
            ),
            value: _trackStockByVariant,
            onChanged: _isSubmitting
                ? null
                : (v) => setState(() => _trackStockByVariant = v),
          ),
          if (activeAttributes.isNotEmpty) ...[
            const Divider(height: AppInsets.lg),
            Text(
              'Atributos opcionales al agregar al carrito',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppInsets.xs),
            Text(
              'Elige solo los atributos que aplican a este producto (ej. Color o Talla en gorras). Si no marcas ninguno, no se mostrarán en Ventas.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppInsets.sm),
            Wrap(
              spacing: AppInsets.xs,
              runSpacing: AppInsets.xs,
              children: [
                for (final attr in activeAttributes)
                  FilterChip(
                    label: Text(attr.name),
                    selected: _optionalAttributeIds.contains(attr.id),
                    onSelected: _isSubmitting
                        ? null
                        : (selected) => setState(() {
                            if (selected) {
                              _optionalAttributeIds.add(attr.id);
                            } else {
                              _optionalAttributeIds.remove(attr.id);
                            }
                          }),
                  ),
              ],
            ),
          ],
          const Divider(height: AppInsets.lg),
          Text(
            'Agregar variante',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppInsets.sm),
          if (activeAttributes.isNotEmpty) ...[
            for (final attr in activeAttributes) ...[
              Text(
                attr.name,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppInsets.xs),
              Wrap(
                spacing: AppInsets.xs,
                runSpacing: AppInsets.xs,
                children: [
                  for (final val in attr.activeValues)
                    FilterChip(
                      label: Text(val.name),
                      selected: _selectedByAttribute[attr.id]?.id == val.id,
                      onSelected: _isSubmitting
                          ? null
                          : (_) => _toggleAttributeValue(val),
                    ),
                ],
              ),
              const SizedBox(height: AppInsets.sm),
            ],
          ] else if (widget.onManageVariants != null) ...[
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop(false);
                widget.onManageVariants?.call();
              },
              icon: const Icon(Icons.style_outlined),
              label: const Text('Configurar atributos en Variantes'),
            ),
            const SizedBox(height: AppInsets.sm),
          ],
          TextField(
            controller: _labelController,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => _refreshSuggestedSku(),
            decoration: const InputDecoration(
              labelText: 'Nombre de la variante',
              hintText: 'Ej. Abierta · Negro · M',
            ),
          ),
          const SizedBox(height: AppInsets.sm),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _skuController,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => _userEditedSku = true,
                  decoration: const InputDecoration(
                    labelText: 'SKU variante *',
                    hintText: 'Ej. GOR-PLA-ABI-001',
                  ),
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Precio (opc.)',
                    prefixText: '\$',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppInsets.sm),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: _isSubmitting ? null : _addDraft,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar a la lista'),
            ),
          ),
          const SizedBox(height: AppInsets.lg),
          Text(
            'Variantes asignadas (${_drafts.length})',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppInsets.sm),
          if (_drafts.isEmpty)
            Text(
              'Sin variantes. Este producto se operará de forma directa.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else
            Card.outlined(
              child: Column(
                children: [
                  for (var i = 0; i < _drafts.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      dense: true,
                      title: Text(
                        _drafts[i].label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: _drafts[i].isActive
                              ? null
                              : TextDecoration.lineThrough,
                        ),
                      ),
                      subtitle: Text(
                        [
                          _drafts[i].sku,
                          if (_drafts[i].salePrice != null)
                            Formatters.formatMoney(_drafts[i].salePrice!),
                          if (!_drafts[i].isActive) 'Inactiva',
                        ].join(' · '),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: _drafts[i].isActive
                                ? 'Desactivar'
                                : 'Activar',
                            icon: Icon(
                              _drafts[i].isActive
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: _isSubmitting
                                ? null
                                : () => setState(
                                    () => _drafts[i].isActive =
                                        !_drafts[i].isActive,
                                  ),
                          ),
                          IconButton(
                            tooltip: 'Quitar',
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: colors.error,
                            ),
                            onPressed: _isSubmitting
                                ? null
                                : () => setState(() => _drafts.removeAt(i)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
