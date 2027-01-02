import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/package.dart';
import '../catalog_cards.dart';

/// Tarjeta compacta de presentación del catálogo global con conteo de productos.
class PackageCard extends StatelessWidget {
  const PackageCard({
    super.key,
    required this.package,
    required this.productCount,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
  });

  final Package package;
  final int productCount;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final countText = productCount == 1
        ? '1 producto'
        : '$productCount productos';

    return AppDataListCard(
      onTap: (isBusy || package.isSystem) ? null : onEdit,
      minHeight: 84,
      padding: const EdgeInsets.all(AppInsets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        package.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!package.isActive) ...[
                      const SizedBox(width: AppInsets.xs),
                      const CatalogStatusBadge(
                        isActive: false,
                        activeLabel: 'Activa',
                        inactiveLabel: 'Inactiva',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppInsets.xs),
                Wrap(
                  spacing: AppInsets.xs,
                  runSpacing: AppInsets.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (package.isSystem)
                      CatalogMetaChip(
                        icon: Icons.lock_outline_rounded,
                        label: 'Sistema',
                        backgroundColor: colors.surfaceContainerHighest,
                        foregroundColor: colors.onSurfaceVariant,
                      ),
                    Text(
                      countText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (package.hasDescription) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    package.description!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          AppActionPopover(
            headerLabel: 'Acciones',
            actions: [
              if (!package.isSystem)
                AppPopoverAction(
                  icon: Icons.edit_outlined,
                  title: 'Editar presentación',
                  onTap: isBusy ? null : onEdit,
                ),
              AppPopoverAction(
                icon: package.isActive
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                title: package.isActive
                    ? 'Desactivar presentación'
                    : 'Activar presentación',
                isDestructive: package.isActive,
                onTap: isBusy ? null : onToggleActive,
              ),
            ],
            triggerBuilder: (context, controller) => IconButton(
              tooltip: 'Más opciones',
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: isBusy
                  ? null
                  : () => controller.isOpen
                        ? controller.close()
                        : controller.open(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tabla de escritorio/tablet para el catálogo global de presentaciones.
class PackagesDataTable extends StatelessWidget {
  const PackagesDataTable({
    super.key,
    required this.packages,
    required this.productCounts,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
  });

  final List<Package> packages;
  final Map<String, int> productCounts;
  final bool isBusy;
  final ValueChanged<Package> onEdit;
  final ValueChanged<Package> onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return AppDataTableCard(
      columnSpacing: AppInsets.xl,
      columns: const [
        DataColumn(label: Text('Presentación')),
        DataColumn(label: Text('Descripción')),
        DataColumn(label: Text('Productos'), numeric: true),
        DataColumn(label: Text('Estado')),
        DataColumn(label: Text('Acciones')),
      ],
      rows: packages
          .map(
            (pkg) => DataRow(
              cells: [
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Wrap(
                      spacing: AppInsets.xs,
                      runSpacing: AppInsets.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          pkg.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (pkg.isSystem)
                          CatalogMetaChip(
                            icon: Icons.lock_outline_rounded,
                            label: 'Sistema',
                            backgroundColor: colors.surfaceContainerHighest,
                            foregroundColor: colors.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ),
                ),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      pkg.hasDescription ? pkg.description! : '—',
                      style: pkg.hasDescription ? null : mutedStyle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(Text('${productCounts[pkg.id] ?? 0}')),
                DataCell(
                  CatalogStatusBadge(
                    isActive: pkg.isActive,
                    activeLabel: 'Activa',
                    inactiveLabel: 'Inactiva',
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!pkg.isSystem)
                        IconButton(
                          tooltip: 'Editar presentación',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: isBusy ? null : () => onEdit(pkg),
                        ),
                      IconButton(
                        tooltip: pkg.isActive
                            ? 'Desactivar presentación'
                            : 'Activar presentación',
                        icon: Icon(
                          pkg.isActive
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: pkg.isActive ? colors.error : colors.primary,
                        ),
                        onPressed: isBusy ? null : () => onToggleActive(pkg),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
          .toList(growable: false),
    );
  }
}
