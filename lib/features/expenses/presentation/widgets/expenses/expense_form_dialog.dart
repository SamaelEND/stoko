import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/timezone_controller.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/expense_category.dart';

/// Valores capturados en el formulario de gasto.
final class ExpenseFormValues extends Equatable {
  const ExpenseFormValues({
    required this.concept,
    required this.amount,
    required this.categoryId,
    this.personId,
    this.registeredByPersonId,
    this.note,
  });

  final String concept;
  final Money amount;
  final String categoryId;
  final String? personId;
  final String? registeredByPersonId;
  final String? note;

  @override
  List<Object?> get props => [
    concept,
    amount,
    categoryId,
    personId,
    registeredByPersonId,
    note,
  ];
}

/// Formulario adaptativo (bottom sheet en móvil, diálogo en escritorio)
/// para registrar o editar un gasto.
Future<bool?> showExpenseFormDialog({
  required BuildContext context,
  Expense? initialExpense,
  required List<ExpenseCategory> categories,
  required List<Person> people,
  String? suggestedRegisteredByPersonId,
  required Future<String?> Function(ExpenseFormValues values) onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _ExpenseFormDialog(
      initialExpense: initialExpense,
      categories: categories,
      people: people,
      suggestedRegisteredByPersonId: suggestedRegisteredByPersonId,
      onSave: onSave,
    ),
  );
}

class _ExpenseFormDialog extends StatefulWidget {
  const _ExpenseFormDialog({
    this.initialExpense,
    required this.categories,
    required this.people,
    this.suggestedRegisteredByPersonId,
    required this.onSave,
  });

  final Expense? initialExpense;
  final List<ExpenseCategory> categories;
  final List<Person> people;
  final String? suggestedRegisteredByPersonId;
  final Future<String?> Function(ExpenseFormValues values) onSave;

  @override
  State<_ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<_ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _conceptController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  String? _selectedCategoryId;
  String? _selectedPersonId;
  String? _selectedRegisteredById;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialExpense != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialExpense;
    _conceptController = TextEditingController(text: initial?.concept ?? '');
    _amountController = TextEditingController(
      text: initial?.amount.toString() ?? '',
    );
    _noteController = TextEditingController(text: initial?.note ?? '');
    _selectedCategoryId = initial?.categoryId;
    _selectedPersonId = initial?.personId;
    _selectedRegisteredById = _isEditing
        ? initial?.registeredByPersonId
        : widget.suggestedRegisteredByPersonId;
    // Si la categoría o persona inicial ya no existe (inactiva), se limpia.
    if (_selectedCategoryId != null &&
        !widget.categories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = null;
    }
    if (_selectedPersonId != null &&
        !widget.people.any((p) => p.id == _selectedPersonId)) {
      _selectedPersonId = null;
    }
    if (_selectedRegisteredById != null &&
        !widget.people.any((p) => p.id == _selectedRegisteredById)) {
      _selectedRegisteredById = null;
    }
  }

  @override
  void dispose() {
    _conceptController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryId == null) {
      setState(() => _errorMessage = 'Selecciona una categoría de gasto.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSave(
      ExpenseFormValues(
        concept: _conceptController.text,
        amount: Money.parse(_amountController.text),
        categoryId: _selectedCategoryId!,
        personId: _selectedPersonId,
        registeredByPersonId: _selectedRegisteredById,
        note: _noteController.text,
      ),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final activeCategories = widget.categories
        .where((c) => c.isActive || c.id == widget.initialExpense?.categoryId)
        .toList(growable: false);
    final selectedCategory = activeCategories
        .where((c) => c.id == _selectedCategoryId)
        .firstOrNull;
    final categoryDescription = selectedCategory?.description;
    final peopleEntries = <DropdownMenuEntry<String?>>[
      const DropdownMenuEntry<String?>(value: null, label: 'Sin asignar'),
      for (final person in widget.people)
        DropdownMenuEntry<String?>(value: person.id, label: person.displayName),
    ];

    return AppModalLayout(
      title: _isEditing ? 'Editar gasto' : 'Nuevo gasto',
      subtitle: _isEditing
          ? null
          : 'El gasto se asocia a la sesión abierta del punto.',
      confirmText: _isEditing ? 'Guardar cambios' : 'Registrar gasto',
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _conceptController,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              decoration: const InputDecoration(
                labelText: 'Concepto',
                hintText: 'Ej. Gasolina, Insumos, Luz',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa el concepto del gasto.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              decoration: const InputDecoration(
                labelText: 'Monto',
                hintText: 'Ej. 150.50',
                prefixText: '\$ ',
              ),
              validator: (value) {
                final raw = value?.trim() ?? '';
                if (raw.isEmpty) return 'Ingresa el monto del gasto.';
                try {
                  final amount = Money.parse(raw);
                  if (amount.isZero || amount.isNegative) {
                    return 'El monto debe ser mayor a cero.';
                  }
                } on FormatException {
                  return 'Monto inválido. Usa punto decimal (ej. 150.50).';
                }
                return null;
              },
            ),
            const SizedBox(height: AppInsets.lg),
            SmartDropdownField<String>(
              label: 'Categoría de gasto',
              hintText: 'Selecciona una categoría',
              initialValue: _selectedCategoryId,
              enabled: !_isSubmitting,
              leadingIcon: const Icon(Icons.category_outlined),
              entries: [
                for (final category in activeCategories)
                  DropdownMenuEntry<String>(
                    value: category.id,
                    label: category.name,
                  ),
              ],
              onSelected: (value) =>
                  setState(() => _selectedCategoryId = value),
              validator: (_) => _selectedCategoryId == null
                  ? 'Selecciona una categoría de gasto.'
                  : null,
            ),
            if (categoryDescription != null &&
                categoryDescription.isNotEmpty) ...[
              const SizedBox(height: AppInsets.xs),
              Text(
                categoryDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppInsets.lg),
            SmartDropdownField<String?>(
              label: 'Persona que gastó (opcional)',
              hintText: 'Buscar por nombre o alias',
              initialValue: _selectedPersonId,
              enabled: !_isSubmitting,
              leadingIcon: const Icon(Icons.person_outline_rounded),
              filterCallback: (entries, filter) {
                final query = normalizeTimezoneSearch(filter);
                if (query.isEmpty) return entries;
                return entries
                    .where(
                      (e) =>
                          e.value == null ||
                          normalizeTimezoneSearch(e.label).contains(query),
                    )
                    .toList(growable: false);
              },
              entries: peopleEntries,
              onSelected: (value) => setState(() => _selectedPersonId = value),
            ),
            const SizedBox(height: AppInsets.lg),
            SmartDropdownField<String?>(
              label: 'Registrado por (opcional)',
              hintText: 'Buscar por nombre o alias',
              initialValue: _selectedRegisteredById,
              enabled: !_isSubmitting,
              leadingIcon: const Icon(Icons.badge_outlined),
              filterCallback: (entries, filter) {
                final query = normalizeTimezoneSearch(filter);
                if (query.isEmpty) return entries;
                return entries
                    .where(
                      (e) =>
                          e.value == null ||
                          normalizeTimezoneSearch(e.label).contains(query),
                    )
                    .toList(growable: false);
              },
              entries: peopleEntries,
              onSelected: (value) =>
                  setState(() => _selectedRegisteredById = value),
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _noteController,
              enabled: !_isSubmitting,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                hintText: 'Detalle adicional del gasto',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
