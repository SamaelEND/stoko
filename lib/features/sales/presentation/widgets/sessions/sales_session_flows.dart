import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../people/domain/entities/person.dart';
import '../../../../reports/presentation/cubit/reports_cubit.dart';
import '../../../../service_points/domain/entities/service_point.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/domain/entities/work_shift.dart';
import '../../cubit/sale_cart_cubit.dart';
import 'work_session_controls.dart';
import 'work_shift_modal.dart';

/// Construye los flujos de sesión/turno de Ventas (iniciar, relevar y cerrar).
/// Al cerrar sesión con éxito también vacía el carrito en curso.
({
  VoidCallback? onOpenSession,
  VoidCallback? onSwitchShift,
  VoidCallback? onCloseSession,
})
buildSalesSessionFlows({
  required BuildContext context,
  required ServicePoint activePoint,
  required List<Person> attendingPeople,
  required WorkSession? openSession,
  required WorkShift? openShift,
  required String? activeOperatorName,
  required bool hasSyncedReports,
  required bool hasItems,
  VoidCallback? onGoToPeople,
}) {
  final onOpenSession =
      activePoint.isActive &&
          hasItems &&
          hasSyncedReports &&
          openSession == null
      ? () => runOpenWorkSessionFlow(
          context: context,
          servicePointName: activePoint.name,
          people: attendingPeople,
          onGoToPeople: onGoToPeople,
          timezoneId: activePoint.timezone,
          onSubmit: ({description, operatorPersonId, required openedAt}) =>
              context.read<ReportsCubit>().openWorkSession(
                servicePointId: activePoint.id,
                description: description,
                operatorPersonId: operatorPersonId,
                shiftLabel: description,
                openedAt: openedAt,
              ),
        )
      : null;
  final onSwitchShift = activePoint.isActive && openSession != null
      ? () => runSwitchWorkShiftFlow(
          context: context,
          servicePointName: activePoint.name,
          people: attendingPeople,
          onGoToPeople: onGoToPeople,
          currentShift: openShift,
          currentOperatorName: activeOperatorName,
          timezoneId: activePoint.timezone,
          onSubmit: ({personId, label, required switchedAt}) =>
              context.read<ReportsCubit>().switchWorkShift(
                servicePointId: activePoint.id,
                sessionId: openSession.id,
                personId: personId,
                label: label,
                switchedAt: switchedAt,
              ),
        )
      : null;
  final onCloseSession = activePoint.isActive && openSession != null
      ? () => runCloseWorkSessionFlow(
          context: context,
          session: openSession,
          timezoneId: activePoint.timezone,
          onConfirmClose: () async {
            final reportsCubit = context.read<ReportsCubit>();
            final cartCubit = context.read<SaleCartCubit>();
            final error = await reportsCubit.closeWorkSession(
              servicePointId: activePoint.id,
              sessionId: openSession.id,
            );
            if (error == null) cartCubit.clear();
            return error;
          },
        )
      : null;

  return (
    onOpenSession: onOpenSession,
    onSwitchShift: onSwitchShift,
    onCloseSession: onCloseSession,
  );
}
