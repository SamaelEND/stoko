import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import '../../../../../core/utils/formatters.dart';
import '../../../domain/entities/movement_log_entry.dart';
import '../../../domain/entities/person_consumption_summary.dart';
import '../../../domain/entities/reconciliation_snapshot.dart';
import '../../../domain/utils/cuts_pdf_exporter.dart';
import '../../../domain/utils/report_exporter.dart';
import '../../../domain/utils/report_pdf_exporter.dart';
import '../../../domain/utils/sales_history_pdf_exporter.dart';
import 'cuts_export_modal.dart';

Uint8List? _cachedRobotoRegular;
Uint8List? _cachedRobotoBold;

Future<({Uint8List? regular, Uint8List? bold})> _loadRobotoPdfFonts() async {
  if (_cachedRobotoRegular != null && _cachedRobotoBold != null) {
    return (regular: _cachedRobotoRegular, bold: _cachedRobotoBold);
  }
  try {
    final regularData = await rootBundle.load(
      'assets/fonts/Roboto-Regular.ttf',
    );
    final boldData = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
    _cachedRobotoRegular = regularData.buffer.asUint8List(
      regularData.offsetInBytes,
      regularData.lengthInBytes,
    );
    _cachedRobotoBold = boldData.buffer.asUint8List(
      boldData.offsetInBytes,
      boldData.lengthInBytes,
    );
  } catch (_) {
    // Fallback a fuentes integradas si el entorno no tiene assets cargados.
  }
  return (regular: _cachedRobotoRegular, bold: _cachedRobotoBold);
}

String _sanitizeFileName(String raw) {
  return raw.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
}

/// Guarda bytes mediante FilePicker y garantiza escritura en disco en escritorio.
Future<bool> _saveExportFile({
  required String dialogTitle,
  required String fileName,
  required List<int> bytes,
  String? mimeType,
}) async {
  final payload = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  final savedUri = mimeType != null
      ? await FilePicker.saveFile(
          dialogTitle: dialogTitle,
          fileName: fileName,
          bytes: payload,
          mimeType: mimeType,
        )
      : await FilePicker.saveFile(
          dialogTitle: dialogTitle,
          fileName: fileName,
          bytes: payload,
        );
  if (savedUri == null) return false;
  if (savedUri.scheme == 'file') {
    final file = File(savedUri.toFilePath());
    if (!file.existsSync() || file.lengthSync() != payload.length) {
      await file.writeAsBytes(payload, flush: true);
    }
  }
  return true;
}

/// Codifica CSV con BOM UTF-8 (`\uFEFF`) para compatibilidad directa con Excel.
List<int> _encodeUtf8Csv(String csvContent) => utf8.encode('\uFEFF$csvContent');

/// Exporta el Historial de ventas a archivo CSV plano con columna de sesión.
Future<String?> exportSalesHistoryCsvFile({
  required String servicePointName,
  required List<MovementLogEntry> entries,
  Map<String, String> sessionLabelsById = const {},
  String? timezoneId,
}) async {
  final csvContent = ReportExporter.buildSalesHistoryCsv(
    entries,
    sessionLabelsById: sessionLabelsById,
    timezoneId: timezoneId,
  );
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Historial de ventas (CSV)',
    fileName:
        'historial_ventas_${_sanitizeFileName(servicePointName)}_$stamp.csv',
    bytes: _encodeUtf8Csv(csvContent),
    mimeType: 'text/csv',
  );
  return saved ? 'Historial de ventas exportado a CSV.' : null;
}

/// Exporta el Historial de ventas a PDF offline con tablas separadas por sesión.
Future<String?> exportSalesHistoryPdfFile({
  required String servicePointName,
  required List<MovementLogEntry> entries,
  required String sessionsSummary,
  required List<String> orderedSessionIds,
  Map<String, String> sessionLabelsById = const {},
  String? timezoneId,
}) async {
  final fonts = await _loadRobotoPdfFonts();
  final groups = SalesHistoryPdfExporter.groupBySession(
    entries: entries,
    orderedSessionIds: orderedSessionIds,
    sessionLabelsById: sessionLabelsById,
  );
  final bytes = await SalesHistoryPdfExporter.buildSalesHistoryPdf(
    servicePointName: servicePointName,
    groups: groups,
    sessionsSummary: sessionsSummary,
    timezoneId: timezoneId,
    regularFontBytes: fonts.regular,
    boldFontBytes: fonts.bold,
  );
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Historial de ventas (PDF)',
    fileName:
        'historial_ventas_${_sanitizeFileName(servicePointName)}_$stamp.pdf',
    bytes: bytes,
  );
  return saved ? 'Historial de ventas exportado a PDF.' : null;
}

/// Exporta la Bitácora de movimientos a archivo CSV con fecha/hora en el nombre.
Future<String?> exportMovementLogCsvFile({
  required String servicePointName,
  required List<MovementLogEntry> entries,
  Map<String, String> sessionLabelsById = const {},
  String? timezoneId,
}) async {
  final csvContent = ReportExporter.buildMovementLogCsv(
    entries,
    sessionLabelsById: sessionLabelsById,
    timezoneId: timezoneId,
  );
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Bitácora (CSV)',
    fileName: 'bitacora_${_sanitizeFileName(servicePointName)}_$stamp.csv',
    bytes: _encodeUtf8Csv(csvContent),
    mimeType: 'text/csv',
  );
  return saved ? 'Bitácora exportada a CSV.' : null;
}

/// Exporta la Bitácora de movimientos a archivo PDF offline con fecha/hora en el nombre.
Future<String?> exportMovementLogPdfFile({
  required String servicePointName,
  required List<MovementLogEntry> entries,
  Map<String, String> sessionLabelsById = const {},
  List<String> orderedSessionIds = const [],
  String? scopeSummary,
  String? timezoneId,
}) async {
  final fonts = await _loadRobotoPdfFonts();
  final bytes = await ReportPdfExporter.buildMovementLogPdf(
    servicePointName: servicePointName,
    entries: entries,
    sessionLabelsById: sessionLabelsById,
    orderedSessionIds: orderedSessionIds,
    scopeSummary: scopeSummary,
    timezoneId: timezoneId,
    regularFontBytes: fonts.regular,
    boldFontBytes: fonts.bold,
  );
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Bitácora (PDF)',
    fileName: 'bitacora_${_sanitizeFileName(servicePointName)}_$stamp.pdf',
    bytes: bytes,
  );
  return saved ? 'Bitácora exportada a PDF.' : null;
}

/// Exporta los cortes guardados a archivo CSV según el alcance elegido.
Future<String?> exportSnapshotsCsvFile({
  required String servicePointName,
  required List<ReconciliationSnapshot> snapshots,
  CutsExportScope scope = CutsExportScope.both,
  String? timezoneId,
}) async {
  final filtered = switch (scope) {
    CutsExportScope.byProduct =>
      snapshots.where((s) => s.isProductCut).toList(growable: false),
    CutsExportScope.byCategory =>
      snapshots.where((s) => s.isCategoryCut).toList(growable: false),
    CutsExportScope.both => snapshots,
  };
  final csvContent = ReportExporter.buildSnapshotsCsv(
    filtered,
    timezoneId: timezoneId,
  );
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Cortes (CSV)',
    fileName: 'cortes_${_sanitizeFileName(servicePointName)}_$stamp.csv',
    bytes: _encodeUtf8Csv(csvContent),
    mimeType: 'text/csv',
  );
  return saved ? 'Cortes exportados a CSV.' : null;
}

/// Exporta los cortes guardados a archivo PDF offline (tablas separadas por tipo).
Future<String?> exportCutsPdfFile({
  required String servicePointName,
  required List<ReconciliationSnapshot> snapshots,
  required CutsExportScope scope,
}) async {
  final productCuts = scope == CutsExportScope.byCategory
      ? const <ReconciliationSnapshot>[]
      : snapshots.where((s) => s.isProductCut).toList(growable: false);
  final categoryCuts = scope == CutsExportScope.byProduct
      ? const <ReconciliationSnapshot>[]
      : snapshots.where((s) => s.isCategoryCut).toList(growable: false);

  final fonts = await _loadRobotoPdfFonts();
  final bytes = await CutsPdfExporter.buildCutsPdf(
    servicePointName: servicePointName,
    productCuts: productCuts,
    categoryCuts: categoryCuts,
    regularFontBytes: fonts.regular,
    boldFontBytes: fonts.bold,
  );
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Cortes (PDF)',
    fileName: 'cortes_${_sanitizeFileName(servicePointName)}_$stamp.pdf',
    bytes: bytes,
  );
  return saved ? 'Cortes exportados a PDF.' : null;
}

/// Exporta el consumo por personal a archivo CSV.
Future<String?> exportPersonConsumptionCsvFile({
  required String servicePointName,
  required List<PersonConsumptionSummary> summaries,
}) async {
  final csvContent = ReportExporter.buildPersonConsumptionCsv(summaries);
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Consumo por personal (CSV)',
    fileName: 'consumos_${_sanitizeFileName(servicePointName)}_$stamp.csv',
    bytes: _encodeUtf8Csv(csvContent),
    mimeType: 'text/csv',
  );
  return saved ? 'Consumos exportados a CSV.' : null;
}

/// Exporta el consumo por personal a archivo PDF offline.
Future<String?> exportPersonConsumptionPdfFile({
  required String servicePointName,
  required List<PersonConsumptionSummary> summaries,
}) async {
  final fonts = await _loadRobotoPdfFonts();
  final bytes = await ReportPdfExporter.buildPersonConsumptionPdf(
    servicePointName: servicePointName,
    summaries: summaries,
    regularFontBytes: fonts.regular,
    boldFontBytes: fonts.bold,
  );
  final stamp = Formatters.formatFileTimestamp();
  final saved = await _saveExportFile(
    dialogTitle: 'Guardar Consumo por personal (PDF)',
    fileName: 'consumos_${_sanitizeFileName(servicePointName)}_$stamp.pdf',
    bytes: bytes,
  );
  return saved ? 'Consumos exportados a PDF.' : null;
}
