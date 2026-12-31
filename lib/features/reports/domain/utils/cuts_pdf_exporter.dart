import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/utils/formatters.dart';
import '../../../../core/value_objects/quantity.dart';
import '../entities/reconciliation_snapshot.dart';

/// Generador 100 % offline de PDF para los cortes guardados, separando en
/// tablas dedicadas los cortes por producto y los cortes por categoría.
abstract final class CutsPdfExporter {
  static Future<Uint8List> buildCutsPdf({
    required String servicePointName,
    required List<ReconciliationSnapshot> productCuts,
    required List<ReconciliationSnapshot> categoryCuts,
    DateTime? generatedAt,
    Uint8List? regularFontBytes,
    Uint8List? boldFontBytes,
  }) async {
    final theme = (regularFontBytes != null && boldFontBytes != null)
        ? pw.ThemeData.withFont(
            base: pw.Font.ttf(ByteData.sublistView(regularFontBytes)),
            bold: pw.Font.ttf(ByteData.sublistView(boldFontBytes)),
          )
        : null;
    final doc = pw.Document(theme: theme);
    final now = generatedAt ?? DateTime.now();

    final title = (productCuts.isNotEmpty && categoryCuts.isNotEmpty)
        ? 'Stoko · Cortes de inventario (Producto y Categoría)'
        : productCuts.isNotEmpty
        ? 'Stoko · Cortes por producto'
        : 'Stoko · Cortes por categoría';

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
                    title,
                    style: pw.TextStyle(
                      fontSize: 17,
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
              pw.Text(
                'Generado: ${Formatters.formatDateTime(now)}',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          if (productCuts.isNotEmpty) ...[
            pw.Text(
              'Cortes por producto (${productCuts.length})',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            _buildCutsTable(productCuts, firstColumnHeader: 'Producto'),
            if (categoryCuts.isNotEmpty) pw.SizedBox(height: 18),
          ],
          if (categoryCuts.isNotEmpty) ...[
            pw.Text(
              'Cortes por categoría (${categoryCuts.length})',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            _buildCutsTable(categoryCuts, firstColumnHeader: 'Categoría'),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildCutsTable(
    List<ReconciliationSnapshot> cuts, {
    required String firstColumnHeader,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.blue50),
          children: [
            for (final header in [
              'Fecha',
              firstColumnHeader,
              'Alcance',
              'Bodega sist.',
              'Venta sist.',
              'Esperado',
              'Conteo manual',
              'Diferencia',
              'Nota',
            ])
              _cell(header, bold: true),
          ],
        ),
        for (final snap in cuts) _buildRow(snap),
      ],
    );
  }

  static pw.TableRow _buildRow(ReconciliationSnapshot snap) {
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
        _cell(snap.countTarget.label),
        _cell('${snap.expectedWarehouse.format(allowDecimals: allow)} $unit'),
        _cell('${snap.expectedSales.format(allowDecimals: allow)} $unit'),
        _cell('${snap.expectedForTarget.format(allowDecimals: allow)} $unit'),
        _cell(
          '${snap.manualCount.format(allowDecimals: allow)} $unit',
          bold: true,
        ),
        _cell(diffText, bold: true, color: diffColor),
        _cell(snap.note?.isNotEmpty == true ? snap.note! : '—'),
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
