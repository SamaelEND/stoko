import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Controladores mutables para una presentación/empaque en edición.
class ProductPackageDraft {
  ProductPackageDraft({String name = '', String quantity = ''})
    : nameController = TextEditingController(text: name),
      qtyController = TextEditingController(text: quantity);

  final TextEditingController nameController;
  final TextEditingController qtyController;

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
  }
}

/// Tarjeta de captura de una presentación/empaque dentro de `ProductFormDialog`.
class ProductPackageDraftCard extends StatelessWidget {
  const ProductPackageDraftCard({
    super.key,
    required this.index,
    required this.draft,
    required this.baseUnit,
    required this.allowDecimals,
    required this.usePackages,
    required this.isSubmitting,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final ProductPackageDraft draft;
  final String baseUnit;
  final bool allowDecimals;
  final bool usePackages;
  final bool isSubmitting;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final pkgName = draft.nameController.text.trim();
    final rawQty = draft.qtyController.text.trim();
    final unit = baseUnit.trim();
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
                  onPressed: isSubmitting ? null : onRemove,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppInsets.xs),
            TextFormField(
              controller: draft.nameController,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => onChanged(),
              decoration: const InputDecoration(
                labelText: 'Nombre del empaque',
                hintText: 'Ej. Caja, Reja, Paquete',
              ),
              validator: (value) =>
                  usePackages && (value == null || value.trim().isEmpty)
                  ? 'Ingresa el nombre del empaque.'
                  : null,
            ),
            const SizedBox(height: AppInsets.md),
            TextFormField(
              controller: draft.qtyController,
              keyboardType: TextInputType.numberWithOptions(
                decimal: allowDecimals,
              ),
              onChanged: (_) => onChanged(),
              decoration: InputDecoration(
                labelText: 'Cantidad por empaque',
                hintText: allowDecimals ? 'Ej. 2.5' : 'Ej. 24',
                suffixText: unit,
              ),
              validator: (value) =>
                  usePackages && (value == null || value.trim().isEmpty)
                  ? 'Ingresa cuántas unidades trae.'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
