import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../catalogs/domain/entities/person.dart';
import '../../../catalogs/domain/utils/product_sku_generator.dart';

/// Selector opcional de cliente para la venta en curso (por defecto Cliente general).
class SaleCartCustomerField extends StatelessWidget {
  const SaleCartCustomerField({
    super.key,
    required this.people,
    required this.selectedPersonId,
    required this.enabled,
    required this.onPersonSelected,
  });

  final List<Person> people;
  final int? selectedPersonId;
  final bool enabled;
  final ValueChanged<int?> onPersonSelected;

  List<DropdownMenuEntry<int?>> _filterEntries(
    List<DropdownMenuEntry<int?>> entries,
    String filter,
  ) {
    if (filter.trim().isEmpty) return entries;
    final peopleById = {for (final person in people) person.id: person};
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
    if (people.isEmpty) return const SizedBox.shrink();
    return SmartDropdownField<int?>(
      label: 'Cliente (opcional)',
      hintText: 'Buscar por nombre o alias',
      initialValue: selectedPersonId,
      enabled: enabled,
      filterCallback: _filterEntries,
      entries: [
        const DropdownMenuEntry<int?>(value: null, label: 'Cliente general'),
        for (final person in people)
          DropdownMenuEntry<int?>(value: person.id, label: person.displayName),
      ],
      onSelected: onPersonSelected,
    );
  }
}
