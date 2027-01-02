import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/popovers/app_period_filter_section.dart';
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

        return AppFilterPanelFrame(
          title: 'Filtros',
          activeCount: _activeCount,
          filteredCount: expenses.length,
          totalCount: expenses.length,
          onClearAll: onClearAll,
          onClose: close,
          children: [
            AppPeriodFilterSection(
              selected: period,
              onChanged: onPeriodChanged,
              timezoneId: timezoneId,
            ),
            if (activeCategories.isNotEmpty) ...[
              const SizedBox(height: AppInsets.lg),
              AppFilterSectionLabel(
                label: 'CATEGORÍA',
                actionLabel: selectedCategoryIds.isNotEmpty ? 'Todas' : null,
                onAction: () => onCategoryIdsChanged(const {}),
              ),
              const SizedBox(height: AppInsets.xs),
              for (final category in activeCategories)
                AppFilterCheckRow(
                  label: category.name,
                  count: countByCategory[category.id] ?? 0,
                  checked: selectedCategoryIds.contains(category.id),
                  onTap: () {
                    final next = {...selectedCategoryIds};
                    if (!next.add(category.id)) {
                      next.remove(category.id);
                    }
                    onCategoryIdsChanged(next);
                  },
                ),
            ],
            if (people.isNotEmpty) ...[
              const SizedBox(height: AppInsets.lg),
              AppFilterSectionLabel(
                label: 'PERSONA (GASTÓ)',
                actionLabel: selectedPersonIds.isNotEmpty ? 'Todas' : null,
                onAction: () => onPersonIdsChanged(const {}),
              ),
              const SizedBox(height: AppInsets.xs),
              for (final person in people)
                AppFilterCheckRow(
                  icon: Icons.person_outline_rounded,
                  label: person.displayName,
                  count: countByPerson[person.id] ?? 0,
                  checked: selectedPersonIds.contains(person.id),
                  onTap: () {
                    final next = {...selectedPersonIds};
                    if (!next.add(person.id)) {
                      next.remove(person.id);
                    }
                    onPersonIdsChanged(next);
                  },
                ),
            ],
            if (workSessions.isNotEmpty) ...[
              const SizedBox(height: AppInsets.lg),
              AppFilterSectionLabel(
                label: 'SESIÓN DE TRABAJO',
                actionLabel: selectedSessionIds.isNotEmpty ? 'Todas' : null,
                onAction: () => onSessionIdsChanged(const {}),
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
                  checked: selectedSessionIds.contains(session.id),
                  onTap: () {
                    final next = {...selectedSessionIds};
                    if (!next.add(session.id)) {
                      next.remove(session.id);
                    }
                    onSessionIdsChanged(next);
                  },
                ),
            ],
          ],
        );
      },
    );
  }
}
