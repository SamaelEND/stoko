import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/people/domain/entities/person.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/inventory_item.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/presentation/widgets/stock/movement_bottom_sheet.dart';
import 'package:stoko/features/inventory/presentation/widgets/quick_sale_sheet.dart';

void main() {
  final product = Product(
    id: '1',
    categoryId: '1',
    sku: 'GOR-001',
    name: 'Gorra Negra',
    baseUnit: 'pza',
    allowDecimals: false,
    salePrice: Money.parse('150.00'),
    isActive: true,
  );
  final item = InventoryItem(
    product: product,
    categoryName: 'Gorras',
    warehouseStock: Quantity.fromInt(5),
    salesStock: Quantity.fromInt(10),
    hasPointStock: true,
  );

  testWidgets(
    'Nueva venta prellena cantidad 1 y autocalcula monto total con precio unitario',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      RegisterMovementRequest? captured;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () => showQuickSaleSheet(
                  context: context,
                  servicePointId: '1',
                  items: [item],
                  people: const [],
                  type: MovementType.sale,
                  onSubmit: (req) async {
                    captured = req;
                    return null;
                  },
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownMenu<InventoryItem>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GOR-001 · Gorra Negra').last);
      await tester.pumpAndSettle();

      // Al seleccionar producto, cantidad = 1 y monto = 150.00 automáticamente.
      final qtyField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Cantidad en pza'),
      );
      final costField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Monto total (opcional)'),
      );
      expect(qtyField.controller!.text, '1');
      expect(costField.controller!.text, '150.00');

      // Al cambiar cantidad a 3, el monto se actualiza a 450.00.
      await tester.enterText(
        find.widgetWithText(TextField, 'Cantidad en pza'),
        '3',
      );
      await tester.pumpAndSettle();
      expect(costField.controller!.text, '450.00');

      await tester.ensureVisible(find.text('Registrar venta'));
      await tester.tap(find.text('Registrar venta'));
      await tester.pumpAndSettle();

      expect(captured, isNotNull);
      expect(captured!.inputQuantity, Quantity.fromInt(3));
      expect(captured!.totalCost, Money.parse('450.00'));
    },
  );

  testWidgets(
    'Uso interno ofrece Operación vs Personal y atajo para crear personal cuando no existe',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var navigatedToPeople = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () => showQuickSaleSheet(
                  context: context,
                  servicePointId: '1',
                  items: [item],
                  people: const <Person>[],
                  type: MovementType.internalUse,
                  onSubmit: (_) async => null,
                  onGoToPeople: () => navigatedToPeople = true,
                ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      // Por defecto está en Operación; al cambiar a Personal muestra el botón para crearlo.
      await tester.tap(find.text('Personal'));
      await tester.pumpAndSettle();

      expect(find.text('Aún no hay personal registrado.'), findsOneWidget);
      await tester.ensureVisible(find.text('Ir a crear personal'));
      await tester.tap(find.text('Ir a crear personal'));
      await tester.pumpAndSettle();

      expect(navigatedToPeople, isTrue);
    },
  );

  testWidgets(
    'MovementBottomSheet en Uso interno replica Operación vs Personal y atajo a crear personal',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var navigatedToPeople = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () => showMovementBottomSheet(
                  context: context,
                  servicePointId: '1',
                  item: item,
                  type: MovementType.internalUse,
                  people: const <Person>[],
                  onSubmit: (_) async => null,
                  onGoToPeople: () => navigatedToPeople = true,
                ),
                child: const Text('Abrir movimiento'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir movimiento'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Personal'));
      await tester.pumpAndSettle();

      expect(find.text('Aún no hay personal registrado.'), findsOneWidget);
      await tester.ensureVisible(find.text('Ir a crear personal'));
      await tester.tap(find.text('Ir a crear personal'));
      await tester.pumpAndSettle();

      expect(navigatedToPeople, isTrue);
    },
  );
}
