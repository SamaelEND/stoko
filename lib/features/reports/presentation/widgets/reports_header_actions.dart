import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../core/utils/extensions/notification_utils.dart';
import '../../../inventory/domain/entities/category.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../domain/entities/reconciliation_snapshot.dart';
import '../../domain/utils/sales_history_filter.dart';
import '../cubit/reports_state.dart';
import '../views/reports_view.dart';
import 'cuts/cut_hub_tab.dart';
import 'cuts/cuts_export_modal.dart';
import 'movement_log/movement_log_export_modal.dart';
import 'cuts/reconciliation_export_actions.dart';
import 'sales_history/sales_history_export_modal.dart';

/// Acciones de exportación y menú contextual para la cabecera de [ReportsView].
abstract final class ReportsHeaderActions {
  static Map<String, String> _sessionLabelsMap(
    ReportsState state, {
    String? timezoneId,
  }) {
    return {
      for (final s in state.workSessions)
        s.id: formatWorkSessionLabel(s, timezoneId: timezoneId),
    };
  }

  static Future<void> _runExport(
    BuildContext context, {
    required Future<String?> Function() task,
    required String errorPrefix,
  }) async {
    try {
      final msg = await task();
      if (msg != null && context.mounted) {
        context.showNotificationSuccess(message: msg);
      }
    } catch (error) {
      if (!context.mounted) return;
      context.showNotificationError(message: '$errorPrefix: $error');
    }
  }

  static Future<void> exportCutsCsv(
    BuildContext context, {
    required String servicePointName,
    required List<ReconciliationSnapshot> snapshots,
    String? timezoneId,
  }) async {
    final scope = await showCutsExportModal(
      context: context,
      formatLabel: 'CSV',
      confirmIcon: Icons.download_rounded,
      productCutsCount: snapshots.where((s) => s.isProductCut).length,
      categoryCutsCount: snapshots.where((s) => s.isCategoryCut).length,
    );
    if (scope == null || !context.mounted) return;
    await _runExport(
      context,
      task: () => exportSnapshotsCsvFile(
        servicePointName: servicePointName,
        snapshots: snapshots,
        scope: scope,
        timezoneId: timezoneId,
      ),
      errorPrefix: 'No se pudo exportar CSV',
    );
  }

  static Future<void> exportCutsPdf(
    BuildContext context, {
    required String servicePointName,
    required List<ReconciliationSnapshot> snapshots,
  }) async {
    final scope = await showCutsExportModal(
      context: context,
      formatLabel: 'PDF',
      confirmIcon: Icons.picture_as_pdf_outlined,
      productCutsCount: snapshots.where((s) => s.isProductCut).length,
      categoryCutsCount: snapshots.where((s) => s.isCategoryCut).length,
    );
    if (scope == null || !context.mounted) return;
    await _runExport(
      context,
      task: () => exportCutsPdfFile(
        servicePointName: servicePointName,
        snapshots: snapshots,
        scope: scope,
      ),
      errorPrefix: 'No se pudo exportar PDF',
    );
  }

  static Future<void> exportSalesHistoryCsv(
    BuildContext context, {
    required ReportsState reportsState,
    required String servicePointName,
    String? timezoneId,
  }) async {
    final salesEntries = reportsState.movementLog
        .where((e) => SalesHistoryFilter.isSalesHistoryType(e.movement.type))
        .toList(growable: false);
    final selection = await showSalesHistoryExportModal(
      context: context,
      title: 'Exportar historial de ventas a CSV',
      confirmLabel: 'Exportar CSV',
      confirmIcon: Icons.download_rounded,
      servicePointName: servicePointName,
      entries: salesEntries,
      workSessions: reportsState.workSessions,
      timezoneId: timezoneId,
    );
    if (selection == null || !context.mounted) return;
    await _runExport(
      context,
      task: () => exportSalesHistoryCsvFile(
        servicePointName: servicePointName,
        entries: selection.entries,
        sessionLabelsById: _sessionLabelsMap(
          reportsState,
          timezoneId: timezoneId,
        ),
        timezoneId: timezoneId,
      ),
      errorPrefix: 'No se pudo exportar CSV',
    );
  }

  static Future<void> exportSalesHistoryPdf(
    BuildContext context, {
    required ReportsState reportsState,
    required String servicePointName,
    String? timezoneId,
  }) async {
    final salesEntries = reportsState.movementLog
        .where((e) => SalesHistoryFilter.isSalesHistoryType(e.movement.type))
        .toList(growable: false);
    final selection = await showSalesHistoryExportModal(
      context: context,
      title: 'Exportar historial de ventas a PDF',
      confirmLabel: 'Exportar PDF',
      confirmIcon: Icons.picture_as_pdf_outlined,
      servicePointName: servicePointName,
      entries: salesEntries,
      workSessions: reportsState.workSessions,
      timezoneId: timezoneId,
    );
    if (selection == null || !context.mounted) return;
    await _runExport(
      context,
      task: () => exportSalesHistoryPdfFile(
        servicePointName: servicePointName,
        entries: selection.entries,
        sessionsSummary: selection.sessionsSummary,
        orderedSessionIds: selection.orderedSessionIds,
        sessionLabelsById: _sessionLabelsMap(
          reportsState,
          timezoneId: timezoneId,
        ),
        timezoneId: timezoneId,
      ),
      errorPrefix: 'No se pudo exportar PDF',
    );
  }

  static Future<void> exportLogCsv(
    BuildContext context, {
    required ReportsState reportsState,
    required List<Category> categories,
    required String servicePointName,
    String? timezoneId,
  }) async {
    final selection = await showMovementLogExportModal(
      context: context,
      title: 'Exportar bitácora a CSV',
      confirmLabel: 'Exportar CSV',
      confirmIcon: Icons.download_rounded,
      servicePointName: servicePointName,
      entries: reportsState.movementLog,
      categories: categories,
      workSessions: reportsState.workSessions,
      timezoneId: timezoneId,
    );
    if (selection == null || !context.mounted) return;
    await _runExport(
      context,
      task: () => exportMovementLogCsvFile(
        servicePointName: servicePointName,
        entries: selection.entries,
        sessionLabelsById: _sessionLabelsMap(
          reportsState,
          timezoneId: timezoneId,
        ),
        timezoneId: timezoneId,
      ),
      errorPrefix: 'No se pudo exportar CSV',
    );
  }

  static Future<void> exportLogPdf(
    BuildContext context, {
    required ReportsState reportsState,
    required List<Category> categories,
    required String servicePointName,
    String? timezoneId,
  }) async {
    final selection = await showMovementLogExportModal(
      context: context,
      title: 'Exportar bitácora a PDF',
      confirmLabel: 'Exportar PDF',
      confirmIcon: Icons.picture_as_pdf_outlined,
      servicePointName: servicePointName,
      entries: reportsState.movementLog,
      categories: categories,
      workSessions: reportsState.workSessions,
      timezoneId: timezoneId,
    );
    if (selection == null || !context.mounted) return;
    await _runExport(
      context,
      task: () => exportMovementLogPdfFile(
        servicePointName: servicePointName,
        entries: selection.entries,
        sessionLabelsById: _sessionLabelsMap(
          reportsState,
          timezoneId: timezoneId,
        ),
        orderedSessionIds: selection.orderedSessionIds,
        scopeSummary: selection.scopeSummary,
        timezoneId: timezoneId,
      ),
      errorPrefix: 'No se pudo exportar PDF',
    );
  }

  static Future<void> exportConsumptionCsv(
    BuildContext context, {
    required String servicePointName,
    required ReportsState reportsState,
  }) => _runExport(
    context,
    task: () => exportPersonConsumptionCsvFile(
      servicePointName: servicePointName,
      summaries: reportsState.personConsumption,
    ),
    errorPrefix: 'No se pudo exportar CSV',
  );

  static Future<void> exportConsumptionPdf(
    BuildContext context, {
    required String servicePointName,
    required ReportsState reportsState,
  }) => _runExport(
    context,
    task: () => exportPersonConsumptionPdfFile(
      servicePointName: servicePointName,
      summaries: reportsState.personConsumption,
    ),
    errorPrefix: 'No se pudo exportar PDF',
  );

  static Widget? buildOverflowMenu(
    BuildContext context, {
    required ReportSection section,
    required CutSegment cutSegment,
    required ReportsState reportsState,
    required List<Category> categories,
    required String servicePointName,
    String? timezoneId,
  }) {
    if (section == ReportSection.sales) {
      final hasSales = reportsState.movementLog.any(
        (e) => SalesHistoryFilter.isSalesHistoryType(e.movement.type),
      );
      return _buildPopoverTrigger([
        AppPopoverAction(
          icon: Icons.download_rounded,
          title: 'Exportar CSV',
          onTap: hasSales
              ? () => exportSalesHistoryCsv(
                  context,
                  reportsState: reportsState,
                  servicePointName: servicePointName,
                  timezoneId: timezoneId,
                )
              : null,
        ),
        AppPopoverAction(
          icon: Icons.picture_as_pdf_outlined,
          title: 'Exportar PDF',
          onTap: hasSales
              ? () => exportSalesHistoryPdf(
                  context,
                  reportsState: reportsState,
                  servicePointName: servicePointName,
                  timezoneId: timezoneId,
                )
              : null,
        ),
      ]);
    }

    if (section == ReportSection.log) {
      final hasEntries = reportsState.movementLog.isNotEmpty;
      return _buildPopoverTrigger([
        AppPopoverAction(
          icon: Icons.download_rounded,
          title: 'Exportar CSV',
          onTap: hasEntries
              ? () => exportLogCsv(
                  context,
                  reportsState: reportsState,
                  categories: categories,
                  servicePointName: servicePointName,
                  timezoneId: timezoneId,
                )
              : null,
        ),
        AppPopoverAction(
          icon: Icons.picture_as_pdf_outlined,
          title: 'Exportar PDF',
          onTap: hasEntries
              ? () => exportLogPdf(
                  context,
                  reportsState: reportsState,
                  categories: categories,
                  servicePointName: servicePointName,
                  timezoneId: timezoneId,
                )
              : null,
        ),
      ]);
    }

    if (section == ReportSection.consumption) {
      final hasData = reportsState.personConsumption.isNotEmpty;
      return _buildPopoverTrigger([
        AppPopoverAction(
          icon: Icons.download_rounded,
          title: 'Exportar CSV',
          onTap: hasData
              ? () => exportConsumptionCsv(
                  context,
                  servicePointName: servicePointName,
                  reportsState: reportsState,
                )
              : null,
        ),
        AppPopoverAction(
          icon: Icons.picture_as_pdf_outlined,
          title: 'Exportar PDF',
          onTap: hasData
              ? () => exportConsumptionPdf(
                  context,
                  servicePointName: servicePointName,
                  reportsState: reportsState,
                )
              : null,
        ),
      ]);
    }

    // En Corte, la exportación de CSV/PDF aplica únicamente en el segmento "Cortes".
    if (section == ReportSection.reconciliation &&
        cutSegment == CutSegment.history) {
      final hasSnapshots = reportsState.snapshots.isNotEmpty;
      return _buildPopoverTrigger([
        AppPopoverAction(
          icon: Icons.download_rounded,
          title: 'Exportar CSV',
          onTap: hasSnapshots
              ? () => exportCutsCsv(
                  context,
                  servicePointName: servicePointName,
                  snapshots: reportsState.snapshots,
                  timezoneId: timezoneId,
                )
              : null,
        ),
        AppPopoverAction(
          icon: Icons.picture_as_pdf_outlined,
          title: 'Exportar PDF',
          onTap: hasSnapshots
              ? () => exportCutsPdf(
                  context,
                  servicePointName: servicePointName,
                  snapshots: reportsState.snapshots,
                )
              : null,
        ),
      ]);
    }

    return null;
  }

  static List<Widget> buildDesktopHeaderActions(
    BuildContext context, {
    required ReportSection section,
    required CutSegment cutSegment,
    required ReportsState reportsState,
    required List<Category> categories,
    required String servicePointName,
    String? timezoneId,
  }) {
    final menu = buildOverflowMenu(
      context,
      section: section,
      cutSegment: cutSegment,
      reportsState: reportsState,
      categories: categories,
      servicePointName: servicePointName,
      timezoneId: timezoneId,
    );
    return [?menu];
  }

  static Widget _buildPopoverTrigger(List<AppPopoverAction> actions) {
    return AppActionPopover(
      headerLabel: 'Acciones',
      actions: actions,
      triggerBuilder: (context, controller) => IconButton(
        tooltip: 'Más opciones',
        icon: const Icon(Icons.more_vert_rounded),
        onPressed: () {
          if (controller.isOpen) {
            controller.close();
          } else {
            controller.open();
          }
        },
      ),
    );
  }
}
