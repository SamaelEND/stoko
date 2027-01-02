import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/popovers/app_period_filter_section.dart';
import '../../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/period_filter.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/expense_category.dart';

/// Panel de filtros adaptativo del módulo Gastos: período, categorías,
/// personas (quien gastó) y sesiones, todos combinables y multi-selección.
/// Se construye solo con componentes compatibles con `MenuAnchor` (sin
/// `LayoutBuilder`), por lo que puede mostrarse en popover y bottom sheet.
class ExpenseFilterAnchor extends StatelessWidget {
  const ExpenseFilterAnchor({
    super.key,
    required this.period,
    required this.selectedCategoryIds,
    required this.categories,
    required this.people,
    required this.selectedPersonIds,
    required this.selectedSessionIds,
    required this.workSessions,
    required this.expenses,
    required this.timezoneId,
    required this.onPeriodChanged,
    required this.onCategoryIdsChanged,
    required this.onPersonIdsChanged,
    required this.onSessionIdsChanged,
    required this.onClearAll,
  });

  final PeriodFilter period;
  final Set<String> selectedCategoryIds;
  final List<ExpenseCategory> categories;
  final List<Person> people;
  final Set<String> selectedPersonIds;
  final Set<String> selectedSessionIds;
  final List<WorkSession> workSessions;
  final List<Expense> expenses;
  final String? timezoneId;
  final ValueChanged<PeriodFilter> onPeriodChanged;
  final ValueChanged<Set<String>> onCategoryIdsChanged;
  final ValueChanged<Set<String>> onPersonIdsChanged;
  final ValueChanged<Set<String>> onSessionIdsChanged;
  final VoidCallback onClearAll;

  int get _activeCount =>
      (period.kind != PeriodFilterKind.thisMonth ? 1 : 0) +
      (selectedCategoryIds.isNotEmpty ? 1 : 0) +
      (selectedPersonIds.isNotEmpty ? 1 : 0) +
      (selectedSessionIds.isNotEmpty ? 1 : 0);

  /// Construye los chips de filtros activos para `AppListToolbar` en escritorio/tablet.
  static List<AppActiveFilterChip> buildActiveChips({
    required PeriodFilter period,
    required Set<String> selectedCategoryIds,
    required List<ExpenseCategory> categories,
    required Set<String> selectedPersonIds,
    required List<Person> people,
    required Set<String> selectedSessionIds,
    required List<WorkSession> workSessions,
    required String? timezoneId,
    required ValueChanged<PeriodFilter> onPeriodChanged,
    required ValueChanged<Set<String>> onCategoryIdsChanged,
    required ValueChanged<Set<String>> onPersonIdsChanged,
    required ValueChanged<Set<String>> onSessionIdsChanged,
  }) {
    return [
      if (period.kind != PeriodFilterKind.thisMonth)
        AppActiveFilterChip(
          label: period.formatLabel(
            now: DateTime.now(),
            timezoneId: timezoneId,
          ),
          onRemove: () => onPeriodChanged(const PeriodFilter.thisMonth()),
        ),
      for (final cat in categories)
        if (selectedCategoryIds.contains(cat.id))
          AppActiveFilterChip(
            label: cat.name,
            onRemove: () =>
                onCategoryIdsChanged({...selectedCategoryIds}..remove(cat.id)),
          ),
      for (final person in people)
        if (selectedPersonIds.contains(person.id))
          AppActiveFilterChip(
            label: person.displayName,
            onRemove: () =>
                onPersonIdsChanged({...selectedPersonIds}..remove(person.id)),
          ),
      for (final session in workSessions)
        if (selectedSessionIds.contains(session.id))
          AppActiveFilterChip(
            label: formatWorkSessionLabel(session, timezoneId: timezoneId),
            onRemove: () => onSessionIdsChanged(
              {...selectedSessionIds}..remove(session.id),
            ),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final activeCategories = categories
        .where((c) => c.isActive)
        .toList(growable: false);

    return AdaptiveFilterAnchor(
      activeCount: _activeCount,
      sheetTitle: 'Filtrar gastos',
      contentBuilder: (filterContext, close) {
        final countByCategory = <String, int>{};
        final countByPerson = <String, int>{};
        final countBySession = <String, int>{};
        for (final expense in expenses) {
          countByCategory[expense.categoryId] =
              (countByCategory[expense.categoryId] ?? 0) + 1;
          if (expense.personId != null) {
            countByPerson[expense.personId!] =
                (countByPerson[expense.personId!] ?? 0) + 1;
          }
          if (expense.sessionId != null) {
            countBySession[expense.sessionId!] =
                (countBySession[expense.sessionId!] ?? 0) + 1;
          }
        }

        // Estado local para reflejar cada toque al instante dentro del BottomSheet.
        var localPeriod = period;
        var localCategoryIds = {...selectedCategoryIds};
        var localPersonIds = {...selectedPersonIds};
        var localSessionIds = {...selectedSessionIds};

        return StatefulBuilder(
          builder: (context, setPanelState) {
            final localActiveCount =
                (localPeriod.kind != PeriodFilterKind.thisMonth ? 1 : 0) +
                (localCategoryIds.isNotEmpty ? 1 : 0) +
                (localPersonIds.isNotEmpty ? 1 : 0) +
                (localSessionIds.isNotEmpty ? 1 : 0);

            return AppFilterPanelFrame(
              title: 'Filtros',
              activeCount: localActiveCount,
              filteredCount: expenses.length,
              totalCount: expenses.length,
              onClearAll: () {
                setPanelState(() {
                  localPeriod = const PeriodFilter.thisMonth();
                  localCategoryIds = {};
                  localPersonIds = {};
                  localSessionIds = {};
                });
                onClearAll();
              },
              onClose: close,
              children: [
                AppPeriodFilterSection(
                  selected: localPeriod,
                  onChanged: (next) {
                    setPanelState(() => localPeriod = next);
                    onPeriodChanged(next);
                  },
                  timezoneId: timezoneId,
                ),
                if (activeCategories.isNotEmpty) ...[
                  const SizedBox(height: AppInsets.md),
                  AppFilterSectionLabel(
                    label: 'Categoría',
                    actionLabel: localCategoryIds.isNotEmpty ? 'Todas' : null,
                    onAction: () {
                      setPanelState(() => localCategoryIds = {});
                      onCategoryIdsChanged(const {});
                    },
                  ),
                  const SizedBox(height: AppInsets.xs),
                  for (final category in activeCategories)
                    AppFilterCheckRow(
                      label: category.name,
                      count: countByCategory[category.id] ?? 0,
                      checked: localCategoryIds.contains(category.id),
                      onTap: () {
                        final next = {...localCategoryIds};
                        if (!next.add(category.id)) {
                          next.remove(category.id);
                        }
                        setPanelState(() => localCategoryIds = next);
                        onCategoryIdsChanged(next);
                      },
                    ),
                ],
                if (people.isNotEmpty) ...[
                  const SizedBox(height: AppInsets.md),
                  AppFilterSectionLabel(
                    label: 'Persona (gastó)',
                    actionLabel: localPersonIds.isNotEmpty ? 'Todas' : null,
                    onAction: () {
                      setPanelState(() => localPersonIds = {});
                      onPersonIdsChanged(const {});
                    },
                  ),
                  const SizedBox(height: AppInsets.xs),
                  for (final person in people)
                    AppFilterCheckRow(
                      icon: Icons.person_outline_rounded,
                      label: person.displayName,
                      count: countByPerson[person.id] ?? 0,
                      checked: localPersonIds.contains(person.id),
                      onTap: () {
                        final next = {...localPersonIds};
                        if (!next.add(person.id)) {
                          next.remove(person.id);
                        }
                        setPanelState(() => localPersonIds = next);
                        onPersonIdsChanged(next);
                      },
                    ),
                ],
                if (workSessions.isNotEmpty) ...[
                  const SizedBox(height: AppInsets.md),
                  AppFilterSectionLabel(
                    label: 'Sesión de trabajo',
                    actionLabel: localSessionIds.isNotEmpty ? 'Todas' : null,
                    onAction: () {
                      setPanelState(() => localSessionIds = {});
                      onSessionIdsChanged(const {});
                    },
                  ),
                  const SizedBox(height: AppInsets.xs),
                  for (final session in workSessions)
                    AppFilterCheckRow(
                      icon: session.isOpen
                          ? Icons.play_circle_outline_rounded
                          : Icons.history_toggle_off_rounded,
                      label: formatWorkSessionLabel(
                        session,
                        timezoneId: timezoneId,
                      ),
                      count: countBySession[session.id] ?? 0,
                      checked: localSessionIds.contains(session.id),
                      onTap: () {
                        final next = {...localSessionIds};
                        if (!next.add(session.id)) {
                          next.remove(session.id);
                        }
                        setPanelState(() => localSessionIds = next);
                        onSessionIdsChanged(next);
                      },
                    ),
                ],
              ],
            );
          },
        );
      },
    );
  }
}
