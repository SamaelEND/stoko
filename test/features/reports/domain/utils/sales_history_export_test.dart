import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/movement.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/reports/domain/entities/movement_log_entry.dart';
import 'package:stoko/features/reports/domain/utils/report_exporter.dart';
import 'package:stoko/features/reports/domain/utils/report_pdf_exporter.dart';
import 'package:stoko/features/reports/domain/utils/sales_history_pdf_exporter.dart';
import 'package:stoko/features/reports/presentation/widgets/sales_history/sales_history_export_modal.dart';
import 'package:stoko/features/service_points/domain/entities/work_session.dart';

void main() {
  const product = Product(
    id: '1',
    categoryId: '1',
    sku: 'GOR-001',
    name: 'Gorra Negra',
    baseUnit: 'pza',
    allowDecimals: false,
    isActive: true,
  );

  MovementLogEntry makeEntry({
    required String id,
    required MovementType type,
    String? sessionId,
    Money? cost,
    String? note,
  }) {
    return MovementLogEntry(
      movement: Movement(
        id: id,
        servicePointId: '1',
        productId: product.id,
        sessionId: sessionId,
        type: type,
        zone: StockZone.sales,
        quantity: Quantity.fromInt(2),
        isPositive: true,
        totalCost: cost,
        note: note,
        createdAt: DateTime.utc(2026, 12, 30, 18, 0),
      ),
      product: product,
      categoryName: 'Gorras',
    );
  }

  final entries = [
    makeEntry(
      id: '1',
      type: MovementType.sale,
      sessionId: '1',
      cost: Money.parse('300.00'),
      note: 'Mostrador',
    ),
    makeEntry(
      id: '2',
      type: MovementType.customerReturn,
      sessionId: '2',
      cost: Money.parse('150.00'),
      note: 'Cambio de talla',
    ),
    makeEntry(
      id: '3',
      type: MovementType.sale,
      sessionId: null,
      cost: Money.parse('150.00'),
    ),
  ];

  final sessions = [
    WorkSession(
      id: '1',
      servicePointId: '1',
      openedAt: DateTime.utc(2026, 12, 29, 17, 0),
      closedAt: DateTime.utc(2026, 12, 30, 9, 0),
    ),
    WorkSession(
      id: '2',
      servicePointId: '1',
      openedAt: DateTime.utc(2026, 12, 30, 17, 0),
    ),
  ];

  const labels = {
    '1': '29/dic/2026 11:00 – 03:00',
    '2': '30/dic/2026 11:00 · Abierta',
  };

  test(
    'buildSalesHistoryCsv exporta columnas separadas y devoluciones negativas',
    () {
      final csv = ReportExporter.buildSalesHistoryCsv(
        entries,
        sessionLabelsById: labels,
        timezoneId: 'America/Merida',
      );
      expect(
        csv,
        contains(
          'Fecha,Sesión,Tipo,SKU,Producto,Categoría,Cantidad,Unidad,Cliente,Monto,Nota',
        ),
      );
      expect(csv, contains('300.00'));
      expect(csv, contains('-150.00'));
      expect(csv, contains('29/dic/2026 11:00 – 03:00'));
      expect(csv, contains('Sin sesión'));
    },
  );

  test(
    'SalesHistoryPdfExporter agrupa por sesión y genera PDF válido',
    () async {
      final groups = SalesHistoryPdfExporter.groupBySession(
        entries: entries,
        orderedSessionIds: ['1', '2'],
        sessionLabelsById: labels,
      );
      expect(groups.length, 3);
      expect(groups[0].sessionLabel, labels['1']);
      expect(groups[1].sessionLabel, labels['2']);
      expect(groups[2].sessionLabel, 'Sin sesión');

      final pdfBytes = await SalesHistoryPdfExporter.buildSalesHistoryPdf(
        servicePointName: 'Feria Centro',
        groups: groups,
        sessionsSummary: 'Todas (2)',
        timezoneId: 'America/Merida',
        generatedAt: DateTime.utc(2026, 12, 31, 6, 0),
      );
      expect(ascii.decode(pdfBytes.take(5).toList()), '%PDF-');
    },
  );

  test(
    'ReportPdfExporter.buildMovementLogPdf genera PDF agrupado con alcance',
    () async {
      final pdfBytes = await ReportPdfExporter.buildMovementLogPdf(
        servicePointName: 'Feria Centro',
        entries: entries,
        sessionLabelsById: labels,
        orderedSessionIds: ['1', '2'],
        scopeSummary: 'Sesiones: Todas (2)',
        timezoneId: 'America/Merida',
        generatedAt: DateTime.utc(2026, 12, 31, 6, 0),
      );
      expect(ascii.decode(pdfBytes.take(5).toList()), '%PDF-');
    },
  );

  testWidgets(
    'showSalesHistoryExportModal permite elegir sesiones específicas',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SalesHistoryExportSelection? selection;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () async {
                  selection = await showSalesHistoryExportModal(
                    context: context,
                    title: 'Exportar historial de ventas a PDF',
                    confirmLabel: 'Exportar PDF',
                    confirmIcon: Icons.picture_as_pdf_outlined,
                    servicePointName: 'Feria Centro',
                    entries: entries,
                    workSessions: sessions,
                    timezoneId: 'America/Merida',
                  );
                },
                child: const Text('Exportar'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Exportar'));
      await tester.pumpAndSettle();

      // Desmarcar todas con "Ninguna" y seleccionar únicamente la primera sesión.
      await tester.tap(find.text('Ninguna'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels['1']!));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Exportar PDF'));
      await tester.pumpAndSettle();

      expect(selection, isNotNull);
      expect(selection!.entries.length, 1);
      expect(selection!.entries.single.movement.sessionId, '1');
      expect(selection!.sessionsSummary, labels['1']);
    },
  );
}
