import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/movement.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/reports/domain/entities/movement_log_entry.dart';
import 'package:stoko/features/reports/presentation/widgets/sales_history/sales_history_tab.dart';
import 'package:stoko/features/service_points/domain/entities/work_session.dart';

void main() {
  const category = Category(
    id: '1',
    code: 'GOR',
    name: 'Gorras',
    isActive: true,
  );
  const product = Product(
    id: '1',
    categoryId: '1',
    sku: 'GOR-001',
    name: 'Gorra Negra',
    baseUnit: 'pza',
    allowDecimals: false,
    isActive: true,
  );

  final entries = [
    MovementLogEntry(
      movement: Movement(
        id: '1',
        servicePointId: '1',
        productId: '1',
        sessionId: '1',
        type: MovementType.sale,
        zone: StockZone.sales,
        quantity: Quantity.fromInt(2),
        isPositive: true,
        totalCost: Money.parse('300.00'),
        createdAt: DateTime.utc(2026, 12, 30, 18, 0),
      ),
      product: product,
      categoryName: 'Gorras',
    ),
    MovementLogEntry(
      movement: Movement(
        id: '2',
        servicePointId: '1',
        productId: '1',
        sessionId: '1',
        type: MovementType.customerReturn,
        zone: StockZone.sales,
        quantity: Quantity.fromInt(1),
        isPositive: true,
        note: 'Cambio de talla',
        createdAt: DateTime.utc(2026, 12, 30, 19, 0),
      ),
      product: product,
      categoryName: 'Gorras',
    ),
  ];

  final sessions = [
    WorkSession(
      id: '1',
      servicePointId: '1',
      openedAt: DateTime.utc(2026, 12, 30, 15, 0),
    ),
  ];

  Widget buildApp() {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Scaffold(
        body: SalesHistoryTab(
          entries: entries,
          categories: const [category],
          workSessions: sessions,
          timezoneId: 'America/Merida',
          servicePointName: 'Local Centro',
        ),
      ),
    );
  }

  testWidgets(
    'muestra ventas y devoluciones en solo lectura sin botón de anular',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Gorra Negra'), findsNWidgets(2));
      expect(find.text('Venta'), findsOneWidget);
      expect(find.text('Devolución de cliente'), findsOneWidget);
      expect(find.byTooltip('Anular venta'), findsNothing);
    },
  );

  const sizes = [Size(360, 640), Size(1024, 768), Size(1366, 768)];
  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'SalesHistoryTab sin desbordes en ${size.width.toInt()}x${size.height.toInt()} texto x$scale',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await tester.pumpWidget(buildApp());
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
