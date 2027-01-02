import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/formatters.dart';
import '../../../../core/value_objects/money.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../entities/movement_log_entry.dart';
import 'report_exporter.dart';

/// Grupo de registros de ventas/devoluciones pertenecientes a una misma sesión
/// (o a `Sin sesión`) listo para renderizarse como tabla independiente en PDF.
final class SalesSessionPdfGroup {
  const SalesSessionPdfGroup({
    required this.sessionLabel,
    required this.entries,
  });

  final String sessionLabel;
  final List<MovementLogEntry> entries;
}

/// Generador 100% offline de PDF para `Reportes › Historial de ventas`,
/// con encabezado de alcance y tablas separadas por sesión con subtotales.
abstract final class SalesHistoryPdfExporter {
  static pw.ThemeData? _buildPdfTheme({
    Uint8List? regularFontBytes,
    Uint8List? boldFontBytes,
  }) {
    if (regularFontBytes == null || boldFontBytes == null) return null;
    return pw.ThemeData.withFont(
      base: pw.Font.ttf(ByteData.sublistView(regularFontBytes)),
      bold: pw.Font.ttf(ByteData.sublistView(boldFontBytes)),
    );
  }

  /// Agrupa [entries] por `sessionId` preservando el orden de [orderedSessionIds]
  /// (y dejando `Sin sesión` al final si existen registros sin sesión).
  static List<SalesSessionPdfGroup> groupBySession({
    required List<MovementLogEntry> entries,
    required List<String> orderedSessionIds,
    required Map<String, String> sessionLabelsById,
  }) {
    final grouped = <String?, List<MovementLogEntry>>{};
    for (final entry in entries) {
      grouped.putIfAbsent(entry.movement.sessionId, () => []).add(entry);
    }

    final result = <SalesSessionPdfGroup>[];
    final visited = <String>{};
    for (final id in orderedSessionIds) {
      final list = grouped[id];
      if (list == null || list.isEmpty) continue;
      visited.add(id);
      result.add(
        SalesSessionPdfGroup(
          sessionLabel: sessionLabelsById[id] ?? 'Sesión #$id',
          entries: list,
        ),
      );
    }
    for (final entry in grouped.entries) {
      final id = entry.key;
      if (id == null || visited.contains(id) || entry.value.isEmpty) continue;
      result.add(
        SalesSessionPdfGroup(
          sessionLabel: sessionLabelsById[id] ?? 'Sesión #$id',
          entries: entry.value,
        ),
      );
    }
    final withoutSession = grouped[null];
    if (withoutSession != null && withoutSession.isNotEmpty) {
      result.add(
        SalesSessionPdfGroup(
          sessionLabel: 'Sin sesión',
          entries: withoutSession,
        ),
      );
    }
    return result;
  }

  static Future<Uint8List> buildSalesHistoryPdf({
    required String servicePointName,
    required List<SalesSessionPdfGroup> groups,
    required String sessionsSummary,
    String? timezoneId,
    DateTime? generatedAt,
    Uint8List? regularFontBytes,
    Uint8List? boldFontBytes,
  }) async {
    final doc = pw.Document(
      theme: _buildPdfTheme(
        regularFontBytes: regularFontBytes,
        boldFontBytes: boldFontBytes,
      ),
    );
    final now = generatedAt ?? DateTime.now();
    final allEntries = [for (final g in groups) ...g.entries];
    final overall = _computeTotals(allEntries);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Stoko · Historial de ventas',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue800,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Punto de servicio: $servicePointName',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Sesiones incluidas: $sessionsSummary',
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Generado: ${Formatters.formatDateTime(now, timezoneId: timezoneId)}',
                    style: const pw.TextStyle(
                      fontSize: 9.5,
                      color: PdfColors.grey700,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    _formatTotalsLine(overall),
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) pw.SizedBox(height: 16),
            _buildSessionHeader(groups[i]),
            pw.SizedBox(height: 6),
            _buildSessionTable(groups[i].entries, timezoneId: timezoneId),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildSessionHeader(SalesSessionPdfGroup group) {
    final totals = _computeTotals(group.entries);
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(
              'Sesión: ${group.sessionLabel}',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Text(
            _formatTotalsLine(totals),
            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSessionTable(
    List<MovementLogEntry> entries, {
    String? timezoneId,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1.3),
        1: pw.FlexColumnWidth(1.2),
        2: pw.FlexColumnWidth(2.1),
        3: pw.FlexColumnWidth(0.9),
        4: pw.FlexColumnWidth(1.4),
        5: pw.FlexColumnWidth(1.0),
        6: pw.FlexColumnWidth(2.1),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.blue50),
          children: [
            for (final header in const [
              'Fecha',
              'Tipo',
              'Producto',
              'Cantidad',
              'Cliente',
              'Monto',
              'Nota',
            ])
              _cell(header, bold: true),
          ],
        ),
        for (final entry in entries) _buildRow(entry, timezoneId: timezoneId),
      ],
    );
  }

  static pw.TableRow _buildRow(MovementLogEntry entry, {String? timezoneId}) {
    final m = entry.movement;
    final isReturn = m.type == MovementType.customerReturn;
    final accent = isReturn ? PdfColors.orange800 : PdfColors.green700;
    final qty = m.quantity.format(allowDecimals: entry.product.allowDecimals);
    final productLabel = entry.product.sku.isNotEmpty
        ? '${entry.product.sku} · ${entry.productDisplayName}'
        : entry.productDisplayName;
    final amountText = m.totalCost == null
        ? '—'
        : (isReturn
              ? '-${Formatters.formatMoney(m.totalCost!)}'
              : Formatters.formatMoney(m.totalCost!));
    final noteText = (m.note != null && m.note!.trim().isNotEmpty)
        ? m.note!.trim()
        : '—';

    return pw.TableRow(
      children: [
        _cell(Formatters.formatDateTime(m.createdAt, timezoneId: timezoneId)),
        _cell(
          ReportExporter.movementTypeLabel(m.type),
          bold: true,
          color: accent,
        ),
        _cell(productLabel),
        _cell('$qty ${entry.product.baseUnit}', bold: true),
        _cell(entry.person?.displayName ?? 'Cliente general'),
        _cell(
          amountText,
          bold: m.totalCost != null,
          color: m.totalCost == null ? PdfColors.grey700 : accent,
        ),
        _cell(noteText),
      ],
    );
  }

  static ({int sales, int returns, Money netTotal, bool hasMoney})
  _computeTotals(List<MovementLogEntry> entries) {
    var sales = 0;
    var returns = 0;
    var netTotal = Money.zero;
    var hasMoney = false;
    for (final entry in entries) {
      final m = entry.movement;
      if (m.type == MovementType.sale) {
        sales++;
        if (m.totalCost != null) {
          netTotal = netTotal + m.totalCost!;
          hasMoney = true;
        }
      } else if (m.type == MovementType.customerReturn) {
        returns++;
        if (m.totalCost != null) {
          netTotal = netTotal - m.totalCost!;
          hasMoney = true;
        }
      }
    }
    return (
      sales: sales,
      returns: returns,
      netTotal: netTotal,
      hasMoney: hasMoney,
    );
  }

  static String _formatTotalsLine(
    ({int sales, int returns, Money netTotal, bool hasMoney}) totals,
  ) {
    final parts = <String>[
      '${totals.sales} ${totals.sales == 1 ? 'venta' : 'ventas'}',
      if (totals.returns > 0)
        '${totals.returns} ${totals.returns == 1 ? 'devolución' : 'devoluciones'}',
      if (totals.hasMoney)
        '${totals.returns > 0 ? 'Total neto' : 'Total'}: ${Formatters.formatMoney(totals.netTotal)}',
    ];
    return parts.join(' · ');
  }

  static pw.Widget _cell(String text, {bool bold = false, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8.5,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      ),
    );
  }
}
