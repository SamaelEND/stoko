import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/formatters.dart';
import '../entities/movement_log_entry.dart';
import 'report_exporter.dart';
import 'sales_history_pdf_exporter.dart';

/// Generador 100% offline del PDF de Bitácora con encabezado de alcance,
/// tablas separadas por sesión y columnas independientes para Monto/Costo,
/// Estado y Nota.
abstract final class MovementLogPdfExporter {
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

  static Future<Uint8List> build({
    required String servicePointName,
    required List<MovementLogEntry> entries,
    Map<String, String> sessionLabelsById = const {},
    List<String> orderedSessionIds = const [],
    String? scopeSummary,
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
    final groups = SalesHistoryPdfExporter.groupBySession(
      entries: entries,
      orderedSessionIds: orderedSessionIds,
      sessionLabelsById: sessionLabelsById,
    );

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
                      'Stoko · Bitácora de movimientos',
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
                    if (scopeSummary != null &&
                        scopeSummary.trim().isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(
                        scopeSummary,
                        style: const pw.TextStyle(
                          fontSize: 9.5,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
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
                    'Movimientos: ${entries.length}',
                    style: pw.TextStyle(
                      fontSize: 10.5,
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
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Sesión: ${groups[i].sessionLabel}',
                    style: pw.TextStyle(
                      fontSize: 10.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                  pw.Text(
                    '${groups[i].entries.length} ${groups[i].entries.length == 1 ? 'movimiento' : 'movimientos'}',
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                  children: [
                    for (final header in const [
                      'Fecha',
                      'Tipo',
                      'Producto',
                      'Categoría',
                      'Zona',
                      'Cantidad',
                      'Personal',
                      'Monto / Costo',
                      'Nota',
                    ])
                      _cell(header, bold: true),
                  ],
                ),
                for (final entry in groups[i].entries)
                  _buildRow(entry, timezoneId: timezoneId),
              ],
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.TableRow _buildRow(MovementLogEntry entry, {String? timezoneId}) {
    final m = entry.movement;
    final qty = m.quantity.format(allowDecimals: entry.product.allowDecimals);
    final zone = m.zone.name == 'warehouse' ? 'Bodega' : 'Venta';
    final productLabel = entry.product.sku.isNotEmpty
        ? '${entry.product.sku} · ${entry.productDisplayName}'
        : entry.productDisplayName;
    final noteText = (m.note != null && m.note!.trim().isNotEmpty)
        ? m.note!.trim()
        : '—';

    return pw.TableRow(
      children: [
        _cell(Formatters.formatDateTime(m.createdAt, timezoneId: timezoneId)),
        _cell(ReportExporter.movementTypeLabel(m.type), bold: true),
        _cell(productLabel),
        _cell(entry.categoryName),
        _cell(zone),
        _cell('$qty ${entry.product.baseUnit}', bold: true),
        _cell(entry.person?.displayName ?? '—'),
        _cell(m.totalCost != null ? m.totalCost!.format() : '—'),
        _cell(noteText),
      ],
    );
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
