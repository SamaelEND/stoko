import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../inventory/presentation/widgets/catalog_cards.dart'
    show CatalogMetaChip, CatalogStatusBadge;
import '../../../domain/entities/expense_category.dart';

/// Tabla de escritorio/tablet de categorías de gasto con estado y acciones.
class ExpenseCategoriesTable extends StatelessWidget {
  const ExpenseCategoriesTable({
    super.key,
    required this.categories,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
  });

  final List<ExpenseCategory> categories;
  final bool isBusy;
  final ValueChanged<ExpenseCategory> onEdit;
  final ValueChanged<ExpenseCategory> onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDataTableCard(
      columnSpacing: AppInsets.xl,
      columns: const [
        DataColumn(label: Text('Código')),
        DataColumn(label: Text('Categoría')),
        DataColumn(label: Text('Creada')),
        DataColumn(label: Text('Estado')),
        DataColumn(label: Text('Acciones')),
      ],
      rows: categories
          .map((category) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    category.code,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppInsets.xs,
                          runSpacing: AppInsets.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              category.name,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (category.isSystem)
                              CatalogMetaChip(
                                icon: Icons.lock_outline_rounded,
                                label: 'Sistema',
                                backgroundColor: colors.surfaceContainerHighest,
                                foregroundColor: colors.onSurfaceVariant,
                              ),
                          ],
                        ),
                        if (category.description case final description?)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                DataCell(Text(Formatters.formatDate(category.createdAt))),
                DataCell(
                  CatalogStatusBadge(
                    isActive: category.isActive,
                    activeLabel: 'Activa',
                    inactiveLabel: 'Inactiva',
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!category.isSystem)
                        IconButton(
                          tooltip: 'Editar categoría',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: isBusy ? null : () => onEdit(category),
                        ),
                      IconButton(
                        tooltip: category.isActive
                            ? 'Desactivar categoría'
                            : 'Activar categoría',
                        icon: Icon(
                          category.isActive
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: category.isActive
                              ? colors.error
                              : colors.primary,
                        ),
                        onPressed: isBusy
                            ? null
                            : () => onToggleActive(category),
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

/// Tarjeta compacta de categoría de gasto para listas móviles.
class ExpenseCategoryCard extends StatelessWidget {
  const ExpenseCategoryCard({
    super.key,
    required this.category,
    required this.isBusy,
    required this.onEdit,
    required this.onToggleActive,
  });

  final ExpenseCategory category;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDataListCard(
      onTap: (isBusy || category.isSystem) ? null : onEdit,
      minHeight: 84,
      padding: const EdgeInsets.all(AppInsets.md),
      child: Row(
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
                      CatalogStatusBadge(isActive: category.isActive),
                    ],
                  ],
                ),
                if (category.description case final description?) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppInsets.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainer,
                        borderRadius: BorderRadius.circular(AppRadii.chip),
                      ),
                      child: Text(
                        category.code,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      'Creada ${Formatters.formatDate(category.createdAt)}',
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
