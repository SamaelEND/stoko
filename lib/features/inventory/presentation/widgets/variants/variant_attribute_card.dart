import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/variant_attribute.dart';

/// Tarjeta de un atributo de variante con sus valores y acciones rápidas.
class VariantAttributeCard extends StatelessWidget {
  const VariantAttributeCard({
    super.key,
    required this.attribute,
    required this.showInactiveValues,
    required this.onEdit,
    required this.onToggleActive,
    required this.onAddValue,
    required this.onEditValue,
  });

  final VariantAttribute attribute;
  final bool showInactiveValues;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onAddValue;
  final ValueChanged<VariantAttributeValue> onEditValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final visibleValues = showInactiveValues
        ? attribute.values
        : attribute.activeValues;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppInsets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppInsets.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            attribute.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (attribute.isSystem)
                            Chip(
                              label: const Text('Sistema'),
                              visualDensity: VisualDensity.compact,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                          if (!attribute.isActive)
                            Chip(
                              label: const Text('Inactivo'),
                              visualDensity: VisualDensity.compact,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                        ],
                      ),
                      if (attribute.hasDescription) ...[
                        const SizedBox(height: AppInsets.xs),
                        Text(
                          attribute.description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!attribute.isSystem)
                  IconButton(
                    tooltip: 'Editar atributo',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                IconButton(
                  tooltip: attribute.isActive ? 'Desactivar' : 'Activar',
                  onPressed: onToggleActive,
                  icon: Icon(
                    attribute.isActive
                        ? Icons.toggle_on_rounded
                        : Icons.toggle_off_outlined,
                    color: attribute.isActive
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppInsets.md),
            Wrap(
              spacing: AppInsets.sm,
              runSpacing: AppInsets.sm,
              children: [
                for (final value in visibleValues)
                  ActionChip(
                    avatar: value.isSystem
                        ? Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          )
                        : null,
                    label: Text(
                      value.isActive ? value.name : '${value.name} (inactivo)',
                    ),
                    onPressed: () => onEditValue(value),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Agregar valor'),
                  onPressed: onAddValue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
