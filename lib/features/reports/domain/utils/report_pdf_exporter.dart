import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/formatters.dart';
import '../../../../core/value_objects/quantity.dart';
import '../entities/movement_log_entry.dart';
import '../entities/person_consumption_summary.dart';
import '../entities/reconciliation_row.dart';
import '../entities/reconciliation_snapshot.dart';
import 'report_exporter.dart';

/// Generador 100% offline de reportes PDF para Cuadrante de Cuadre, historial y Bitácora.
abstract final class ReportPdfExporter {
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

  static Future<Uint8List> buildReconciliationPdf({
    required ReconciliationReport report,
    required List<ReconciliationSnapshot> snapshots,
    bool includeProducts = true,
    bool includeSnapshots = true,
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

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    includeProducts && includeSnapshots
                        ? 'Stoko · Cuadrante de Cuadre'
                        : includeSnapshots
                        ? 'Stoko · Historial de cuadres'
                        : 'Stoko · Cuadre de inventario',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Punto de servicio: ${report.servicePointName}',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Generado: ${Formatters.formatDateTime(now)}',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                  if (includeProducts && !report.totalPurchaseCost.isZero) ...[
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Total compras: ${report.totalPurchaseCost.format()}',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          if (includeSnapshots) ...[
            pw.Text(
              'Historial de cuadres (conteo manual vs. sistema)',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            if (snapshots.isEmpty)
              pw.Text(
                'Sin cuadres guardados para este punto de servicio.',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              )
            else
              _buildSnapshotsTable(snapshots),
            if (includeProducts) pw.SizedBox(height: 16),
          ],
          if (includeProducts) ...[
            pw.Text(
              'Detalle por producto',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            _buildProductsTable(report),
          ],
        ],
      ),
    );

    return doc.save();
  }

  /// Genera un PDF offline con la tabla de movimientos de la Bitácora.
  static Future<Uint8List> buildMovementLogPdf({
    required String servicePointName,
    required List<MovementLogEntry> entries,
    Map<int, String> sessionLabelsById = const {},
    DateTime? generatedAt,
    Uint8List? regularFontBytes,
    Uint8List? boldFontBytes,
  }) async {
    final includeSession = sessionLabelsById.isNotEmpty;
    final doc = pw.Document(
      theme: _buildPdfTheme(
        regularFontBytes: regularFontBytes,
        boldFontBytes: boldFontBytes,
      ),
    );
    final now = generatedAt ?? DateTime.now();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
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
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Generado: ${Formatters.formatDateTime(now)}',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey700,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Movimientos: ${entries.length}',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                children: [
                  for (final header in [
                    'Fecha',
                    if (includeSession) 'Sesión',
                    'Tipo',
                    'Producto',
                    'Categoría',
                    'Zona',
                    'Cantidad',
                    'Personal',
                    'Costo / Nota',
                    'Estado',
                  ])
                    _cell(header, bold: true),
                ],
              ),
              for (final entry in entries)
                _buildMovementRow(
                  entry,
                  includeSession: includeSession,
                  sessionLabelsById: sessionLabelsById,
                ),
            ],
          ),
        ],
      ),
    );

    return doc.save();
  }

  /// Genera un PDF offline con el resumen de consumo por personal.
  static Future<Uint8List> buildPersonConsumptionPdf({
    required String servicePointName,
    required List<PersonConsumptionSummary> summaries,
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

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Text(
            'Stoko · Consumo por personal',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Punto de servicio: $servicePointName · Generado: ${Formatters.formatDateTime(now)}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                children: [
                  for (final h in const [
                    'Personal',
                    'SKU',
                    'Producto',
                    'Cantidad',
                  ])
                    _cell(h, bold: true),
                ],
              ),
              for (final summary in summaries)
                for (final item in summary.items)
                  pw.TableRow(
                    children: [
                      _cell(summary.person.displayName, bold: true),
                      _cell(
                        item.product.sku.isNotEmpty ? item.product.sku : '—',
                      ),
                      _cell(item.product.name),
                      _cell(
                        '${item.quantity.format(allowDecimals: item.product.allowDecimals)} ${item.product.baseUnit}',
                        bold: true,
                      ),
                    ],
                  ),
            ],
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.TableRow _buildMovementRow(
    MovementLogEntry entry, {
    required bool includeSession,
    required Map<int, String> sessionLabelsById,
  }) {
    final m = entry.movement;
    final qty = m.quantity.format(allowDecimals: entry.product.allowDecimals);
    final zone = m.zone.name == 'warehouse' ? 'Bodega' : 'Venta';
    final details = <String>[
      if (m.totalCost != null) m.totalCost!.format(),
      if (m.note != null && m.note!.isNotEmpty) m.note!,
    ];
    final productLabel = entry.product.sku.isNotEmpty
        ? '${entry.product.sku} · ${entry.product.name}'
        : entry.product.name;
    final sessionLabel = m.sessionId == null
        ? 'Sin sesión'
        : (sessionLabelsById[m.sessionId!] ?? 'Sesión #${m.sessionId}');

    return pw.TableRow(
      children: [
        _cell(Formatters.formatDateTime(m.createdAt)),
        if (includeSession) _cell(sessionLabel),
        _cell(ReportExporter.movementTypeLabel(m.type), bold: true),
        _cell(productLabel),
        _cell(entry.categoryName),
        _cell(zone),
        _cell('$qty ${entry.product.baseUnit}', bold: true),
        _cell(entry.person?.displayName ?? '—'),
        _cell(details.isEmpty ? '—' : details.join(' · ')),
        _cell(
          m.isVoided ? 'Anulado' : 'Activo',
          bold: m.isVoided,
          color: m.isVoided ? PdfColors.red700 : PdfColors.green700,
        ),
      ],
    );
  }

  static pw.Widget _buildSnapshotsTable(
    List<ReconciliationSnapshot> snapshots,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1.4),
        1: pw.FlexColumnWidth(1.5),
        2: pw.FlexColumnWidth(1.0),
        3: pw.FlexColumnWidth(1.0),
        4: pw.FlexColumnWidth(1.0),
        5: pw.FlexColumnWidth(1.0),
        6: pw.FlexColumnWidth(1.1),
        7: pw.FlexColumnWidth(1.4),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.blue50),
          children: [
            for (final header in const [
              'Fecha',
              'Categoría',
              'Entradas',
              'Ventas',
              'Bodega (sis.)',
              'Venta (sis.)',
              'Conteo real',
              'Descuadre',
            ])
              _cell(header, bold: true),
          ],
        ),
        for (final snap in snapshots) _buildSnapshotRow(snap),
      ],
    );
  }

  static pw.TableRow _buildSnapshotRow(ReconciliationSnapshot snap) {
    final allow = snap.allowDecimals;
    final unit = snap.baseUnit;
    final diff = snap.difference;
    final diffText = diff.isZero
        ? 'Cuadra exacto'
        : diff.isNegative
        ? 'Falta ${Quantity(-diff.value).format(allowDecimals: allow)} $unit'
        : 'Sobra ${diff.format(allowDecimals: allow)} $unit';
    final diffColor = diff.isZero
        ? PdfColors.green700
        : (diff.isNegative ? PdfColors.red700 : PdfColors.orange800);

    return pw.TableRow(
      children: [
        _cell(Formatters.formatDateTime(snap.createdAt)),
        _cell(snap.scopeLabel, bold: true),
        _cell('${snap.entries.format(allowDecimals: allow)} $unit'),
        _cell('${snap.sales.format(allowDecimals: allow)} $unit'),
        _cell('${snap.expectedWarehouse.format(allowDecimals: allow)} $unit'),
        _cell('${snap.expectedSales.format(allowDecimals: allow)} $unit'),
        _cell(
          '${snap.manualCount.format(allowDecimals: allow)} $unit',
          bold: true,
        ),
        _cell(diffText, bold: true, color: diffColor),
      ],
    );
  }

  static pw.Widget _buildProductsTable(ReconciliationReport report) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            for (final header in const [
              'Producto',
              'Categoría',
              'Inicial',
              'Compras',
              'Ajustes',
              'Ventas',
              'Uso int.',
              'Merma',
              'Final (Bod/Vta)',
              'Estado',
            ])
              _cell(header, bold: true),
          ],
        ),
        for (final row in report.rows)
          pw.TableRow(
            children: [
              _cell(
                row.product.sku.isNotEmpty
                    ? '${row.product.sku} · ${row.product.name}'
                    : row.product.name,
                bold: true,
              ),
              _cell(row.categoryName),
              _cell(
                row.initialStock.format(
                  allowDecimals: row.product.allowDecimals,
                ),
              ),
              _cell(
                row.purchases.format(allowDecimals: row.product.allowDecimals),
              ),
              _cell(
                row.netAdjustments.format(
                  allowDecimals: row.product.allowDecimals,
                ),
              ),
              _cell(row.sales.format(allowDecimals: row.product.allowDecimals)),
              _cell(
                row.internalUse.format(
                  allowDecimals: row.product.allowDecimals,
                ),
              ),
              _cell(row.waste.format(allowDecimals: row.product.allowDecimals)),
              _cell(
                '${row.actualFinal.format(allowDecimals: row.product.allowDecimals)} ${row.product.baseUnit} (${row.actualWarehouse.format(allowDecimals: row.product.allowDecimals)}/${row.actualSales.format(allowDecimals: row.product.allowDecimals)})',
              ),
              _cell(
                row.isBalanced ? 'OK' : 'Revisar',
                bold: true,
                color: row.isBalanced ? PdfColors.green700 : PdfColors.red700,
              ),
            ],
          ),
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
