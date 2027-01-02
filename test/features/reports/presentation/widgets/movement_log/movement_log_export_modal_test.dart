import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/movement.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/reports/domain/entities/movement_log_entry.dart';
import 'package:stoko/features/reports/presentation/widgets/movement_log/movement_log_export_modal.dart';
import 'package:stoko/features/service_points/domain/entities/work_session.dart';

void main() {
  const category = Category(id: '1', code: 'BEB-001', name: 'Bebidas');
  const product = Product(
    id: '10',
    categoryId: '1',
    sku: 'BEB-001',
    name: 'Agua 1L',
    baseUnit: 'pza',
  );
  final session1 = WorkSession(
    id: '100',
    servicePointId: '1',
    description: 'Turno tarde',
    openedAt: DateTime.utc(2026, 12, 30, 14),
    closedAt: DateTime.utc(2026, 12, 30, 22),
  );
  final entries = [
    MovementLogEntry(
      movement: Movement(
        id: '1',
        servicePointId: '1',
        productId: '10',
        sessionId: '100',
        type: MovementType.sale,
        zone: StockZone.sales,
        quantity: Quantity.fromInt(2),
        createdAt: DateTime.utc(2026, 12, 30, 16),
      ),
      product: product,
      categoryName: 'Bebidas',
    ),
    MovementLogEntry(
      movement: Movement(
        id: '2',
        servicePointId: '1',
        productId: '10',
        sessionId: '100',
        type: MovementType.transferToSales,
        zone: StockZone.sales,
        quantity: Quantity.fromInt(5),
        createdAt: DateTime.utc(2026, 12, 30, 15),
      ),
      product: product,
      categoryName: 'Bebidas',
    ),
    MovementLogEntry(
      movement: Movement(
        id: '3',
        servicePointId: '1',
        productId: '10',
        sessionId: null,
        type: MovementType.sale,
        zone: StockZone.sales,
        quantity: Quantity.fromInt(1),
        createdAt: DateTime.utc(2026, 12, 30, 23),
      ),
      product: product,
      categoryName: 'Bebidas',
    ),
  ];

  testWidgets(
    'en móvil abre BottomSheet con todo seleccionado, primer acordeón abierto y acordeón exclusivo',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      MovementLogExportSelection? exported;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () async {
                    exported = await showMovementLogExportModal(
                      context: context,
                      title: 'Exportar bitácora a CSV',
                      confirmLabel: 'Exportar CSV',
                      confirmIcon: Icons.download_rounded,
                      servicePointName: 'Feria',
                      entries: entries,
                      categories: const [category],
                      workSessions: [session1],
                    );
                  },
                  child: const Text('Abrir exportación'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir exportación'));
      await tester.pumpAndSettle();

      // En móvil usa BottomSheet y por defecto todo viene seleccionado (3 de 3)
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.textContaining('3 de 3 movimientos'), findsOneWidget);

      // Primer acordeón (SESIÓN DE TRABAJO) está abierto: se ve "Sin sesión"
      expect(find.text('Sin sesión'), findsOneWidget);
      // Desmarcamos "Sin sesión" -> quedan 2 movimientos (solo Turno tarde)
      await tester.tap(find.text('Sin sesión'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 de 3 movimientos'), findsOneWidget);

      // Al abrir TIPO DE MOVIMIENTO se oculta SESIÓN DE TRABAJO (acordeón exclusivo)
      await tester.tap(find.text('TIPO DE MOVIMIENTO'));
      await tester.pumpAndSettle();
      expect(find.text('Sin sesión'), findsNothing);
      expect(find.text('Venta'), findsOneWidget);

      // Desmarcamos todos los tipos con "Ninguno" y marcamos solo "Venta"
      await tester.tap(find.text('Ninguno'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Venta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Venta'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 de 3 movimientos'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Exportar CSV'));
      await tester.pumpAndSettle();

      expect(exported?.entries, hasLength(1));
      expect(exported!.entries.first.movement.id, '1');
      expect(exported!.scopeSummary, contains('Tipos: Venta'));
    },
  );

  testWidgets('en escritorio abre Dialog y exporta todo por defecto', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    MovementLogExportSelection? exported;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () async {
                  exported = await showMovementLogExportModal(
                    context: context,
                    title: 'Exportar bitácora a PDF',
                    confirmLabel: 'Exportar PDF',
                    confirmIcon: Icons.picture_as_pdf_outlined,
                    servicePointName: 'Feria',
                    entries: entries,
                    categories: const [category],
                    workSessions: [session1],
                  );
                },
                child: const Text('Abrir exportación'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir exportación'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Exportar PDF'));
    await tester.pumpAndSettle();

    expect(exported?.entries, hasLength(3));
    expect(exported!.scopeSummary, contains('Sesiones: Todas'));
  });
}
