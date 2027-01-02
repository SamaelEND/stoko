import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/product.dart';
import '../catalog_cards.dart';

/// Tabla de escritorio/tablet para el catálogo global de productos.
/// Muestra máximo 2 empaques visibles (`+N` si hay más), permite abrir el
/// detalle al presionar una fila y mantiene acciones rápidas de edición y estado.
class ProductsDataTable extends StatelessWidget {
  const ProductsDataTable({
    super.key,
    required this.products,
    required this.categoryById,
    required this.isBusy,
    required this.onSelectProduct,
    required this.onEditProduct,
    required this.onEditSalePrice,
    required this.onEditPackages,
    this.onEditVariants,
    required this.onToggleActive,
  });

  final List<Product> products;
  final Map<String, Category> categoryById;
  final bool isBusy;
  final ValueChanged<Product> onSelectProduct;
  final ValueChanged<Product> onEditProduct;
  final ValueChanged<Product> onEditSalePrice;
  final ValueChanged<Product> onEditPackages;
  final ValueChanged<Product>? onEditVariants;
  final ValueChanged<Product> onToggleActive;

  String _formatPackagesPreview(Product product) {
    final packages = product.effectivePackages;
    if (packages.isEmpty) return '—';
    final visible = packages
        .take(2)
        .map(
          (pkg) => pkg.formatLabel(
            baseUnit: product.baseUnit,
            allowDecimals: product.allowDecimals,
          ),
        )
        .join(' · ');
    final extra = packages.length - 2;
    return extra > 0 ? '$visible +$extra' : visible;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final nameStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    Widget capped(double maxWidth, Widget child) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );

    return AppDataTableCard(
      columns: const [
        DataColumn(label: Text('SKU')),
        DataColumn(label: Text('Producto')),
        DataColumn(label: Text('Categoría')),
        DataColumn(label: Text('Unidad')),
        DataColumn(label: Text('Precio'), numeric: true),
        DataColumn(label: Text('Empaques')),
        DataColumn(label: Text('Estado')),
        DataColumn(label: Text('Acciones')),
      ],
      rows: products
          .map((product) {
            final categoryName =
                categoryById[product.categoryId]?.name ?? 'Sin categoría';
            return DataRow(
              onSelectChanged: isBusy ? null : (_) => onSelectProduct(product),
              cells: [
                DataCell(
                  Text(
                    product.sku.isNotEmpty ? product.sku : '—',
                    style: mutedStyle?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                DataCell(capped(260, Text(product.name, style: nameStyle))),
                DataCell(capped(180, Text(categoryName))),
                DataCell(
                  Text(
                    product.allowDecimals
                        ? '${product.baseUnit} (dec.)'
                        : product.baseUnit,
                  ),
                ),
                DataCell(
                  Text(
                    product.salePrice != null
                        ? Formatters.formatMoney(product.salePrice!)
                        : '—',
                    style: product.salePrice != null ? nameStyle : mutedStyle,
                  ),
                ),
                DataCell(
                  capped(
                    220,
                    Text(_formatPackagesPreview(product), style: mutedStyle),
                  ),
                ),
                DataCell(CatalogStatusBadge(isActive: product.isActive)),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar producto',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: isBusy ? null : () => onEditProduct(product),
                      ),
                      IconButton(
                        tooltip: 'Editar precio de venta',
                        icon: const Icon(Icons.sell_outlined),
                        onPressed: isBusy
                            ? null
                            : () => onEditSalePrice(product),
                      ),
                      IconButton(
                        tooltip: 'Presentaciones',
                        icon: const Icon(Icons.inventory_2_outlined),
                        onPressed: isBusy
                            ? null
                            : () => onEditPackages(product),
                      ),
                      if (onEditVariants != null)
                        IconButton(
                          tooltip: 'Variantes',
                          icon: const Icon(Icons.style_outlined),
                          onPressed: isBusy
                              ? null
                              : () => onEditVariants!(product),
                        ),
                      IconButton(
                        tooltip: product.isActive
                            ? 'Desactivar producto'
                            : 'Activar producto',
                        icon: Icon(
                          product.isActive
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: product.isActive
                              ? colors.error
                              : colors.primary,
                        ),
                        onPressed: isBusy
                            ? null
                            : () => onToggleActive(product),
                      ),
                    ],
                  ),
                ),
              ],
            );
          })
          .toList(growable: false),
    );
  }
}
