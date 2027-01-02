import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/category.dart';
import '../catalog_cards.dart';

/// Tarjeta compacta de categoría con conteo de productos y acciones rápidas.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.productCount,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
  });

  final Category category;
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
      onTap: (isBusy || category.isSystem) ? null : onEdit,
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
                        category.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!category.isActive) ...[
                      const SizedBox(width: AppInsets.xs),
                      CatalogStatusBadge(
                        isActive: category.isActive,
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
                    if (category.isSystem)
                      CatalogMetaChip(
                        icon: Icons.lock_outline_rounded,
                        label: 'Sistema',
                        backgroundColor: colors.surfaceContainerHighest,
                        foregroundColor: colors.onSurfaceVariant,
                      ),
                    CatalogMetaChip(
                      icon: Icons.tag_rounded,
                      label: category.code,
                      backgroundColor: colors.surfaceContainer,
                      foregroundColor: colors.onSurface,
                    ),
                    Text(
                      countText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (category.hasDescription) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    category.description!,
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
              if (!category.isSystem)
                AppPopoverAction(
                  icon: Icons.edit_outlined,
                  title: 'Editar categoría',
                  onTap: isBusy ? null : onEdit,
                ),
              AppPopoverAction(
                icon: category.isActive
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                title: category.isActive
                    ? 'Desactivar categoría'
                    : 'Activar categoría',
                isDestructive: category.isActive,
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
