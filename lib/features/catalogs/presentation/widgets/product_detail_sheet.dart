import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/sheets/app_detail_sheet.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/product.dart';
import 'catalog_cards.dart';

/// Abre el detalle del producto usando el estándar adaptativo de Stoko:
/// panel lateral derecho en escritorio/tablet y pantalla completa en móvil.
Future<void> showProductDetailSheet({
  required BuildContext context,
  required Product product,
  required String categoryName,
  required VoidCallback onEdit,
  required VoidCallback onToggleActive,
}) {
  return showAppDetailSheet<void>(
    context: context,
    builder: (sheetContext) => _ProductDetailContent(
      product: product,
      categoryName: categoryName,
      onEdit: () {
        Navigator.of(sheetContext).pop();
        onEdit();
      },
      onToggleActive: () {
        Navigator.of(sheetContext).pop();
        onToggleActive();
      },
    ),
  );
}

class _ProductDetailContent extends StatelessWidget {
  const _ProductDetailContent({
    required this.product,
    required this.categoryName,
    required this.onEdit,
    required this.onToggleActive,
  });

  final Product product;
  final String categoryName;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final packages = product.effectivePackages;
    final subtitle = product.sku.isNotEmpty
        ? '${product.sku} · $categoryName'
        : categoryName;

    return AppDetailLayout(
      title: product.name,
      subtitle: subtitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppInsets.sm,
            runSpacing: AppInsets.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CatalogStatusBadge(isActive: product.isActive),
              Text(
                categoryName,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppInsets.lg),
          _SectionTitle(label: 'INFORMACIÓN GENERAL'),
          const SizedBox(height: AppInsets.sm),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsets.all(AppInsets.md),
              child: Column(
                children: [
                  _DetailRow(
                    label: 'SKU',
                    value: product.sku.isNotEmpty ? product.sku : 'Sin SKU',
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(label: 'Categoría', value: categoryName),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(label: 'Unidad base', value: product.baseUnit),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Precio de venta',
                    value: product.salePrice != null
                        ? '${Formatters.formatMoney(product.salePrice!)} / ${product.baseUnit}'
                        : 'Sin definir',
                  ),
                  const Divider(height: AppInsets.lg),
                  _DetailRow(
                    label: 'Permite decimales',
                    value: product.allowDecimals ? 'Sí' : 'No',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppInsets.xl),
          _SectionTitle(label: 'EMPAQUES (${packages.length})'),
          const SizedBox(height: AppInsets.sm),
          if (packages.isEmpty)
            Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(AppInsets.md),
                child: Text(
                  'Sin empaques configurados. Este producto se opera solo en ${product.baseUnit}.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Card.outlined(
              child: Column(
                children: [
                  for (var i = 0; i < packages.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.inventory_2_outlined,
                        color: colors.primary,
                      ),
                      title: Text(
                        packages[i].name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Equivale a ${packages[i].quantityPerPackage.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}',
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onToggleActive,
              icon: Icon(
                product.isActive
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: product.isActive ? colors.error : colors.primary,
              ),
              label: Text(
                product.isActive ? 'Desactivar' : 'Activar',
                style: TextStyle(
                  color: product.isActive ? colors.error : colors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppInsets.sm),
          Expanded(
            child: FilledButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppInsets.md),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
