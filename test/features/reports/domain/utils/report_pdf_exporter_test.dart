import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/reports/domain/entities/reconciliation_row.dart';
import 'package:stoko/features/reports/domain/entities/reconciliation_snapshot.dart';
import 'package:stoko/features/reports/domain/utils/report_pdf_exporter.dart';

void main() {
  final regularFont = File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync();
  final boldFont = File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync();

  final sampleProduct = Product(
    id: '1',
    categoryId: '1',
    sku: 'COCA-001',
    name: 'Coca-Cola 600ml',
    baseUnit: 'pza',
    allowDecimals: false,
    isActive: true,
  );

  final sampleReport = ReconciliationReport(
    servicePointId: '1',
    servicePointName: 'Feria Sábado',
    rows: [
      ReconciliationRow(
        product: sampleProduct,
        categoryName: 'Refrescos',
        initialStock: Quantity.zero,
        purchases: Quantity.fromInt(24),
        netAdjustments: Quantity.zero,
        sales: Quantity.fromInt(10),
        internalUse: Quantity.fromInt(2),
        waste: Quantity.zero,
        actualWarehouse: Quantity.fromInt(6),
        actualSales: Quantity.fromInt(6),
        purchaseCost: Money.parse('240.00'),
      ),
    ],
  );

  test('genera bytes PDF válidos sin historial de cuadres', () async {
    final bytes = await ReportPdfExporter.buildReconciliationPdf(
      report: sampleReport,
      snapshots: const [],
      generatedAt: DateTime(2026, 12, 12, 22, 30),
      regularFontBytes: regularFont,
      boldFontBytes: boldFont,
    );

    expect(bytes.length, greaterThan(500));
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('genera bytes PDF válidos incluyendo historial con faltante', () async {
    final snapshot = ReconciliationSnapshot(
      id: '1',
      servicePointId: '1',
      categoryId: '1',
      scopeLabel: 'Refrescos',
      baseUnit: 'pza',
      allowDecimals: false,
      entries: Quantity.fromInt(24),
      sales: Quantity.fromInt(10),
      otherOut: Quantity.fromInt(2),
      expectedWarehouse: Quantity.fromInt(6),
      expectedSales: Quantity.fromInt(6),
      manualCount: Quantity.fromInt(9),
      difference: Quantity.fromInt(-3),
      note: 'Faltaron 3 refrescos al cierre',
      createdAt: DateTime(2026, 12, 12, 22, 15),
    );

    final bytes = await ReportPdfExporter.buildReconciliationPdf(
      report: sampleReport,
      snapshots: [snapshot],
      generatedAt: DateTime(2026, 12, 12, 22, 30),
      regularFontBytes: regularFont,
      boldFontBytes: boldFont,
    );

    expect(bytes.length, greaterThan(500));
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('genera PDF solo de cuadre o solo de historial', () async {
    final snapshot = ReconciliationSnapshot(
      id: '1',
      servicePointId: '1',
      categoryId: '1',
      scopeLabel: 'Refrescos',
      baseUnit: 'pza',
      allowDecimals: false,
      entries: Quantity.fromInt(24),
      sales: Quantity.fromInt(10),
      otherOut: Quantity.fromInt(2),
      expectedWarehouse: Quantity.fromInt(6),
      expectedSales: Quantity.fromInt(6),
      manualCount: Quantity.fromInt(9),
      difference: Quantity.fromInt(-3),
      createdAt: DateTime(2026, 12, 12, 22, 15),
    );

    final onlyProducts = await ReportPdfExporter.buildReconciliationPdf(
      report: sampleReport,
      snapshots: [snapshot],
      includeProducts: true,
      includeSnapshots: false,
      regularFontBytes: regularFont,
      boldFontBytes: boldFont,
    );
    final onlyHistory = await ReportPdfExporter.buildReconciliationPdf(
      report: sampleReport,
      snapshots: [snapshot],
      includeProducts: false,
      includeSnapshots: true,
      regularFontBytes: regularFont,
      boldFontBytes: boldFont,
    );

    expect(ascii.decode(onlyProducts.sublist(0, 5)), '%PDF-');
    expect(ascii.decode(onlyHistory.sublist(0, 5)), '%PDF-');
  });
}
