import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/reports/domain/entities/reconciliation_row.dart';
import 'package:stoko/features/reports/domain/utils/report_exporter.dart';

void main() {
  final sampleReport = ReconciliationReport(
    servicePointId: '1',
    servicePointName: 'Feria Sábado',
    rows: [
      ReconciliationRow(
        product: const Product(
          id: '1',
          categoryId: '1',
          name: 'Coca-Cola 600ml',
          baseUnit: 'pza',
        ),
        categoryName: 'Refrescos',
        initialStock: Quantity.fromInt(10),
        purchases: Quantity.fromInt(24),
        netAdjustments: Quantity.zero,
        sales: Quantity.fromInt(14),
        internalUse: Quantity.fromInt(2),
        waste: Quantity.fromInt(1),
        actualWarehouse: Quantity.fromInt(10),
        actualSales: Quantity.fromInt(7),
        purchaseCost: Money.parse('320.50'),
      ),
    ],
  );

  test('buildWhatsAppSummary incluye cuadre, saldos y total de compras', () {
    final text = ReportExporter.buildWhatsAppSummary(sampleReport);

    expect(text, contains('*Resumen de Inventario — Feria Sábado*'));
    expect(text, contains('Coca-Cola 600ml'));
    expect(text, contains('[OK]'));
    expect(text, contains('Final: 17 pza (Bodega: 10 / Venta: 7)'));
    expect(text, contains('*Total gastado en compras:* \$320.50'));
  });

  test('buildReconciliationCsv genera encabezados y fila exacta', () {
    final output = ReportExporter.buildReconciliationCsv(sampleReport);

    expect(output, contains('Producto,Categoría,Unidad,Inicial,Compras'));
    expect(
      output,
      contains(
        'Coca-Cola 600ml,Refrescos,pza,10,24,0,14,2,1,10,7,17,OK,320.50',
      ),
    );
  });
}
