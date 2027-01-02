import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../domain/entities/package.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/product_package.dart';

/// Acción independiente para asignar presentaciones del catálogo al producto,
/// capturando solo la equivalencia en unidad base de cada una.
Future<bool?> showProductPackagesSheet({
  required BuildContext context,
  required Product product,
  required List<Package> catalogPackages,
  required Future<String?> Function(List<ProductPackage> packages) onSave,
  VoidCallback? onManagePresentations,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _ProductPackagesSheet(
      product: product,
      catalogPackages: catalogPackages,
      onSave: onSave,
      onManagePresentations: onManagePresentations,
    ),
  );
}

class _PackageEntry {
  _PackageEntry({required this.package, required String quantity})
    : controller = TextEditingController(text: quantity);

  final Package package;
  final TextEditingController controller;

  void dispose() => controller.dispose();
}

class _ProductPackagesSheet extends StatefulWidget {
  const _ProductPackagesSheet({
    required this.product,
    required this.catalogPackages,
    required this.onSave,
    this.onManagePresentations,
  });

  final Product product;
  final List<Package> catalogPackages;
  final Future<String?> Function(List<ProductPackage> packages) onSave;
  final VoidCallback? onManagePresentations;

  @override
  State<_ProductPackagesSheet> createState() => _ProductPackagesSheetState();
}

class _ProductPackagesSheetState extends State<_ProductPackagesSheet> {
  final List<_PackageEntry> _entries = [];
  final TextEditingController _addQuantityController = TextEditingController();
  String? _selectedPackageId;
  int _addFieldGeneration = 0;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final catalogById = {for (final pkg in widget.catalogPackages) pkg.id: pkg};
    for (final assigned in widget.product.packages) {
      final package =
          catalogById[assigned.packageId] ??
          Package(id: assigned.packageId, name: assigned.name, isActive: true);
      _entries.add(
        _PackageEntry(
          package: package,
          quantity: assigned.quantityPerPackage.format(
            allowDecimals: widget.product.allowDecimals,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.dispose();
    }
    _addQuantityController.dispose();
    super.dispose();
  }

  List<Package> get _availablePackages => widget.catalogPackages
      .where((pkg) => pkg.isActive)
      .toList(growable: false);

  bool get _hasActiveCatalog => _availablePackages.isNotEmpty;

  bool _addEntry() {
    final package = _availablePackages
        .where((pkg) => pkg.id == _selectedPackageId)
        .firstOrNull;
    if (package == null) {
      setState(() => _errorMessage = 'Selecciona una presentación.');
      return false;
    }
    final rawQuantity = _addQuantityController.text.trim();
    if (rawQuantity.isEmpty) {
      setState(() => _errorMessage = 'Ingresa cuántas unidades trae.');
      return false;
    }
    late final Quantity qty;
    try {
      qty = Quantity.parse(rawQuantity);
      if (!qty.isPositive) {
        setState(() => _errorMessage = 'La cantidad debe ser mayor a cero.');
        return false;
      }
      if (!widget.product.allowDecimals && !qty.value.isInteger) {
        setState(
          () => _errorMessage =
              'Este producto no permite decimales en la cantidad.',
        );
        return false;
      }
    } on FormatException catch (error) {
      setState(() => _errorMessage = error.message);
      return false;
    }
    final duplicate = _entries.any((entry) {
      if (entry.package.id != package.id) return false;
      try {
        return Quantity.parse(entry.controller.text.trim()) == qty;
      } on FormatException {
        return false;
      }
    });
    if (duplicate) {
      setState(
        () => _errorMessage =
            'Ya agregaste ${package.name} con esa misma cantidad.',
      );
      return false;
    }
    setState(() {
      _entries.add(_PackageEntry(package: package, quantity: rawQuantity));
      _selectedPackageId = null;
      _addQuantityController.clear();
      _addFieldGeneration++;
      _errorMessage = null;
    });
    return true;
  }

  void _removeEntry(int index) {
    setState(() {
      final removed = _entries.removeAt(index);
      removed.dispose();
      _errorMessage = null;
    });
  }

  Future<void> _submit() async {
    // Si el usuario seleccionó una presentación o escribió una cantidad y pulsó
    // directamente "Guardar presentaciones" sin pulsar "Agregar a la lista",
    // intenta incorporarla primero para no perder su captura.
    if (_selectedPackageId != null ||
        _addQuantityController.text.trim().isNotEmpty) {
      if (!_addEntry()) return;
    }

    final parsed = <ProductPackage>[];
    for (final entry in _entries) {
      final raw = entry.controller.text.trim();
      if (raw.isEmpty) {
        setState(
          () => _errorMessage = 'Ingresa la cantidad de ${entry.package.name}.',
        );
        return;
      }
      try {
        final qty = Quantity.parse(raw);
        if (!qty.isPositive) {
          setState(
            () => _errorMessage =
                'La cantidad de ${entry.package.name} debe ser mayor a cero.',
          );
          return;
        }
        if (!widget.product.allowDecimals && !qty.value.isInteger) {
          setState(
            () => _errorMessage =
                'La cantidad de ${entry.package.name} debe ser un número entero.',
          );
          return;
        }
        parsed.add(
          ProductPackage(
            productId: widget.product.id,
            packageId: entry.package.id,
            name: entry.package.name,
            quantityPerPackage: qty,
          ),
        );
      } on FormatException catch (error) {
        setState(() => _errorMessage = error.message);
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final available = _availablePackages;
    final baseUnit = widget.product.baseUnit;

    return AppModalLayout(
      title: 'Presentaciones',
      subtitle: '${widget.product.name} · ${widget.product.baseUnit}',
      confirmText: 'Guardar presentaciones',
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_hasActiveCatalog) ...[
            Text(
              'No hay presentaciones activas en el catálogo. Crea una para poder asignarla al producto.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (widget.onManagePresentations != null) ...[
              const SizedBox(height: AppInsets.sm),
              OutlinedButton.icon(
                onPressed: _isSubmitting
                    ? null
                    : () {
                        Navigator.of(context).pop(false);
                        widget.onManagePresentations?.call();
                      },
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Ir a presentaciones'),
              ),
            ],
          ] else if (_entries.isEmpty && available.isEmpty)
            Text(
              'Ya asignaste todas las presentaciones activas.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          if (_entries.isNotEmpty) ...[
            for (var i = 0; i < _entries.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppInsets.sm),
                child: _PackageEntryCard(
                  entry: _entries[i],
                  baseUnit: baseUnit,
                  allowDecimals: widget.product.allowDecimals,
                  isSubmitting: _isSubmitting,
                  onRemove: () => _removeEntry(i),
                ),
              ),
          ],
          if (available.isNotEmpty) ...[
            if (_entries.isNotEmpty) ...[const Divider(height: AppInsets.lg)],
            Text(
              'Agregar presentación',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppInsets.sm),
            _buildAddRow(context, available: available, baseUnit: baseUnit),
          ],
        ],
      ),
    );
  }

  Widget _buildAddRow(
    BuildContext context, {
    required List<Package> available,
    required String baseUnit,
  }) {
    final isLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    final dropdown = DropdownButtonFormField<String>(
      key: ValueKey('package_add_$_addFieldGeneration'),
      initialValue: _selectedPackageId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Presentación',
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppInsets.md,
          vertical: 14,
        ),
      ),
      items: available
          .map(
            (pkg) => DropdownMenuItem<String>(
              value: pkg.id,
              child: Text(pkg.name, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(growable: false),
      onChanged: _isSubmitting
          ? null
          : (value) => setState(() => _selectedPackageId = value),
    );
    final quantityField = TextFormField(
      controller: _addQuantityController,
      enabled: !_isSubmitting,
      keyboardType: TextInputType.numberWithOptions(
        decimal: widget.product.allowDecimals,
      ),
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _addEntry(),
      decoration: InputDecoration(
        labelText: 'Cantidad',
        hintText: widget.product.allowDecimals ? '2.5' : '24',
        suffixText: baseUnit,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppInsets.md,
          vertical: 14,
        ),
      ),
    );
    final addButton = IconButton.filledTonal(
      tooltip: 'Agregar a la lista',
      onPressed: _isSubmitting ? null : _addEntry,
      icon: const Icon(Icons.add_rounded),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );

    if (isLargeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          dropdown,
          const SizedBox(height: AppInsets.sm),
          Row(
            children: [
              Expanded(child: quantityField),
              const SizedBox(width: AppInsets.sm),
              addButton,
            ],
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: dropdown),
        const SizedBox(width: AppInsets.sm),
        Expanded(flex: 2, child: quantityField),
        const SizedBox(width: AppInsets.xs),
        addButton,
      ],
    );
  }
}

class _PackageEntryCard extends StatelessWidget {
  const _PackageEntryCard({
    required this.entry,
    required this.baseUnit,
    required this.allowDecimals,
    required this.isSubmitting,
    required this.onRemove,
  });

  final _PackageEntry entry;
  final String baseUnit;
  final bool allowDecimals;
  final bool isSubmitting;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.md,
        vertical: AppInsets.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.field),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              entry.package.name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppInsets.sm),
          SizedBox(
            width: 112,
            child: TextFormField(
              controller: entry.controller,
              enabled: !isSubmitting,
              keyboardType: TextInputType.numberWithOptions(
                decimal: allowDecimals,
              ),
              decoration: InputDecoration(
                isDense: true,
                suffixText: baseUnit,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppInsets.sm,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppInsets.xs),
          IconButton(
            tooltip: 'Quitar presentación',
            onPressed: isSubmitting ? null : onRemove,
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            color: colors.error,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
