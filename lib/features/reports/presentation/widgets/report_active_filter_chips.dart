import 'package:flutter/foundation.dart' hide Category;

import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/utils/day_filter.dart';
import '../../../inventory/domain/entities/category.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../../people/domain/entities/person.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../domain/utils/report_exporter.dart';
import 'cuts/cut_category_section.dart';

/// Etiqueta corta de estado de corte para chips activos.
String cutStatusFilterLabel(CutStatusFilter status) => switch (status) {
  CutStatusFilter.all => 'Todos',
  CutStatusFilter.pendingToday => 'Pendiente hoy',
  CutStatusFilter.cutToday => 'Con corte hoy',
};

/// Construye chips de filtros activos para pestañas de Reportes
/// (Historial de ventas, Bitácora y Consumos).
List<AppActiveFilterChip> buildReportActiveFilterChips({
  DayFilter? dayFilter,
  VoidCallback? onResetDay,
  Set<String> selectedSessionIds = const {},
  List<WorkSession> workSessions = const [],
  ValueChanged<String>? onRemoveSession,
  bool filterWithoutSession = false,
  VoidCallback? onRemoveWithoutSession,
  Set<MovementType> selectedTypes = const {},
  ValueChanged<MovementType>? onRemoveType,
  Set<String> selectedCategoryIds = const {},
  List<Category> categories = const [],
  ValueChanged<String>? onRemoveCategory,
  Set<String> selectedPersonIds = const {},
  List<Person> people = const [],
  ValueChanged<String>? onRemovePerson,
  String? timezoneId,
}) {
  return [
    if (dayFilter != null && dayFilter.isActive && onResetDay != null)
      AppActiveFilterChip(
        label: dayFilter.formatLabel(timezoneId: timezoneId),
        onRemove: onResetDay,
      ),
    if (onRemoveSession != null)
      for (final session in workSessions)
        if (selectedSessionIds.contains(session.id))
          AppActiveFilterChip(
            label: formatWorkSessionLabel(session, timezoneId: timezoneId),
            onRemove: () => onRemoveSession(session.id),
          ),
    if (filterWithoutSession && onRemoveWithoutSession != null)
      AppActiveFilterChip(
        label: 'Sin sesión',
        onRemove: onRemoveWithoutSession,
      ),
    if (onRemoveType != null)
      for (final type in selectedTypes)
        AppActiveFilterChip(
          label: ReportExporter.movementTypeLabel(type),
          onRemove: () => onRemoveType(type),
        ),
    if (onRemoveCategory != null)
      for (final cat in categories)
        if (selectedCategoryIds.contains(cat.id))
          AppActiveFilterChip(
            label: cat.name,
            onRemove: () => onRemoveCategory(cat.id),
          ),
    if (onRemovePerson != null)
      for (final person in people)
        if (selectedPersonIds.contains(person.id))
          AppActiveFilterChip(
            label: person.displayName,
            onRemove: () => onRemovePerson(person.id),
          ),
  ];
}
