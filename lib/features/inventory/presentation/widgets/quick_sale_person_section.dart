import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../people/domain/entities/person.dart';
import '../../domain/utils/product_sku_generator.dart';

/// Sección de asignación de personal para `QuickSaleSheet`.
/// - En `Uso interno`: muestra selector `Operación` vs. `Personal`; al elegir
///   `Personal`, exige seleccionar una persona (buscable por nombre o alias) o
///   ofrece un botón para ir a crear personal si aún no existe ninguno.
/// - En `Nueva venta` / `Devolución`: muestra selector opcional buscable por
///   nombre o alias cuando hay personal registrado.
class QuickSalePersonSection extends StatelessWidget {
  const QuickSalePersonSection({
    super.key,
    required this.isInternalUse,
    required this.assignToPerson,
    required this.people,
    required this.selectedPersonId,
    required this.isSubmitting,
    required this.onAssignToPersonChanged,
    required this.onPersonSelected,
    this.onGoToPeople,
  });

  final bool isInternalUse;
  final bool assignToPerson;
  final List<Person> people;
  final String? selectedPersonId;
  final bool isSubmitting;
  final ValueChanged<bool> onAssignToPersonChanged;
  final ValueChanged<String?> onPersonSelected;
  final VoidCallback? onGoToPeople;

  List<DropdownMenuEntry<String?>> _filterEntries(
    List<DropdownMenuEntry<String?>> entries,
    String filter,
  ) {
    if (filter.trim().isEmpty) return entries;
    final peopleById = {for (final p in people) p.id: p};
    return entries
        .where((entry) {
          final id = entry.value;
          if (id == null) {
            return ProductSkuGenerator.matchesSearchTokens(filter, [
              entry.label,
            ]);
          }
          final person = peopleById[id];
          if (person == null) return false;
          return ProductSkuGenerator.matchesSearchTokens(filter, [
            person.name,
            person.alias,
            person.displayName,
          ]);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (isInternalUse) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '¿Quién usó el producto?',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppInsets.xs),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: false,
                icon: Icon(Icons.kitchen_outlined, size: 18),
                label: Text('Operación'),
              ),
              ButtonSegment<bool>(
                value: true,
                icon: Icon(Icons.person_outline_rounded, size: 18),
                label: Text('Personal'),
              ),
            ],
            selected: {assignToPerson},
            onSelectionChanged: isSubmitting
                ? null
                : (selection) => onAssignToPersonChanged(selection.first),
          ),
          if (assignToPerson) ...[
            const SizedBox(height: AppInsets.md),
            if (people.isEmpty)
              Container(
                padding: const EdgeInsets.all(AppInsets.md),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadii.field),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Aún no hay personal registrado.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppInsets.xs),
                    Text(
                      'Registra al menos una persona para asignar su consumo.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (onGoToPeople != null) ...[
                      const SizedBox(height: AppInsets.sm),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: isSubmitting ? null : onGoToPeople,
                          icon: const Icon(Icons.person_add_outlined, size: 18),
                          label: const Text('Ir a crear personal'),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else
              SmartDropdownField<String?>(
                label: 'Personal (buscar por nombre o alias)',
                hintText: 'Ej. Juan, Memo...',
                initialValue: selectedPersonId,
                enabled: !isSubmitting,
                leadingIcon: const Icon(Icons.person_search_outlined),
                filterCallback: _filterEntries,
                entries: [
                  for (final person in people)
                    DropdownMenuEntry<String?>(
                      value: person.id,
                      label: person.displayName,
                    ),
                ],
                onSelected: onPersonSelected,
              ),
          ],
        ],
      );
    }

    if (people.isEmpty) return const SizedBox.shrink();

    return SmartDropdownField<String?>(
      label: 'Cliente / Personal (opcional)',
      hintText: 'Buscar por nombre o alias',
      initialValue: selectedPersonId,
      enabled: !isSubmitting,
      filterCallback: _filterEntries,
      entries: [
        const DropdownMenuEntry<String?>(value: null, label: 'Cliente general'),
        for (final person in people)
          DropdownMenuEntry<String?>(
            value: person.id,
            label: person.displayName,
          ),
      ],
      onSelected: onPersonSelected,
    );
  }
}

/// Selector de destino físico (`Regresar a stock` vs. `Mandar a merma`) para
/// devoluciones de cliente dentro de `QuickSaleSheet`.
class QuickSaleReturnDestinationSection extends StatelessWidget {
  const QuickSaleReturnDestinationSection({
    super.key,
    required this.sendToWaste,
    required this.isSubmitting,
    required this.onChanged,
  });

  final bool sendToWaste;
  final bool isSubmitting;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Destino del producto devuelto',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppInsets.xs),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(
              value: false,
              icon: Icon(Icons.inventory_2_outlined, size: 18),
              label: Text('Regresar a stock'),
            ),
            ButtonSegment<bool>(
              value: true,
              icon: Icon(Icons.delete_outline_rounded, size: 18),
              label: Text('Mandar a merma'),
            ),
          ],
          selected: {sendToWaste},
          onSelectionChanged: isSubmitting
              ? null
              : (selection) => onChanged(selection.first),
        ),
      ],
    );
  }
}
