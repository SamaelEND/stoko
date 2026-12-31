import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/product.dart';

/// Tarjeta compacta de producto con unidad base, empaque, categoría y acciones rápidas.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.categoryName,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
    this.onTap,
  });

  final Product product;
  final String categoryName;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;

    final packages = product.effectivePackages;

    return AppDataListCard(
      onTap: isBusy ? null : (onTap ?? onEdit),
      minHeight: 84,
      padding: const EdgeInsets.all(AppInsets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            product.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!product.isActive) ...[
                          const SizedBox(width: AppInsets.xs),
                          CatalogStatusBadge(isActive: product.isActive),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppInsets.xs),
                    Wrap(
                      spacing: AppInsets.xs,
                      runSpacing: AppInsets.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (product.sku.isNotEmpty)
                          _MetaChip(
                            icon: Icons.qr_code_2_rounded,
                            label: product.sku,
                            backgroundColor: colors.surfaceContainer,
                            foregroundColor: colors.onSurface,
                          ),
                        Text(
                          categoryName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppActionPopover(
                headerLabel: 'Acciones',
                actions: [
                  AppPopoverAction(
                    icon: Icons.edit_outlined,
                    title: 'Editar producto',
                    onTap: isBusy ? null : onEdit,
                  ),
                  AppPopoverAction(
                    icon: product.isActive
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    title: product.isActive
                        ? 'Desactivar producto'
                        : 'Activar producto',
                    isDestructive: product.isActive,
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
          const SizedBox(height: AppInsets.sm),
          Wrap(
            spacing: AppInsets.xs,
            runSpacing: AppInsets.xs,
            children: [
              _MetaChip(
                icon: Icons.straighten_rounded,
                label: product.baseUnit,
                backgroundColor: colors.surfaceContainer,
                foregroundColor: colors.onSurface,
              ),
              for (final pkg in packages)
                _MetaChip(
                  icon: Icons.inventory_2_outlined,
                  label: pkg.formatLabel(
                    baseUnit: product.baseUnit,
                    allowDecimals: product.allowDecimals,
                  ),
                  backgroundColor: custom.feedbackInfoBg,
                  foregroundColor: custom.feedbackInfo,
                ),
              if (product.allowDecimals)
                _MetaChip(
                  icon: Icons.scale_outlined,
                  label: 'Decimales',
                  backgroundColor: custom.feedbackWarningBg,
                  foregroundColor: custom.feedbackWarning,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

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
      onTap: isBusy ? null : onEdit,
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
                    _MetaChip(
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
              ],
            ),
          ),
          AppActionPopover(
            headerLabel: 'Acciones',
            actions: [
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

/// Tarjeta compacta de persona para consumo interno o ventas.
class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.person,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
  });

  final Person person;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDataListCard(
      onTap: isBusy ? null : onEdit,
      minHeight: 84,
      padding: const EdgeInsets.all(AppInsets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: const Icon(Icons.person_outline_rounded, size: 20),
          ),
          const SizedBox(width: AppInsets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        person.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!person.isActive) ...[
                      const SizedBox(width: AppInsets.xs),
                      CatalogStatusBadge(isActive: person.isActive),
                    ],
                  ],
                ),
                if (person.hasAlias) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    'Alias: ${person.alias!}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          AppActionPopover(
            headerLabel: 'Acciones',
            actions: [
              AppPopoverAction(
                icon: Icons.edit_outlined,
                title: 'Editar persona',
                onTap: isBusy ? null : onEdit,
              ),
              AppPopoverAction(
                icon: person.isActive
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                title: person.isActive
                    ? 'Desactivar persona'
                    : 'Activar persona',
                isDestructive: person.isActive,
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

/// Insignia reutilizable de estado activo/inactivo en tarjetas y tablas de catálogo.
class CatalogStatusBadge extends StatelessWidget {
  const CatalogStatusBadge({
    super.key,
    required this.isActive,
    this.activeLabel = 'Activo',
    this.inactiveLabel = 'Inactivo',
  });

  final bool isActive;
  final String activeLabel;
  final String inactiveLabel;

  @override
  Widget build(BuildContext context) {
    final custom = context.customColors;
    final colors = Theme.of(context).colorScheme;
    final bg = isActive
        ? custom.feedbackSuccessBg
        : colors.surfaceContainerHigh;
    final fg = isActive ? custom.feedbackSuccess : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.sm,
        vertical: AppInsets.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive
                ? Icons.check_circle_outline_rounded
                : Icons.pause_circle_outline_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: AppInsets.xs),
          Text(
            isActive ? activeLabel : inactiveLabel,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.sm,
        vertical: AppInsets.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: AppInsets.xs),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foregroundColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
