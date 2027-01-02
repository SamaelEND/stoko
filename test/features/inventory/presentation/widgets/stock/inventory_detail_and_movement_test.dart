import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/package.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/entities/product_variant.dart';
import 'package:stoko/features/inventory/presentation/widgets/products/product_packages_sheet.dart';
import 'package:stoko/features/inventory/domain/entities/inventory_item.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/sales/presentation/cubit/sale_cart_cubit.dart';
import 'package:stoko/features/inventory/presentation/widgets/stock/inventory_detail_sheet.dart';
import 'package:stoko/features/inventory/presentation/widgets/stock/movement_bottom_sheet.dart';
import 'package:stoko/features/sales/presentation/widgets/cart/sale_add_to_cart_dialog.dart';

InventoryItem _buildSampleItem({required bool trackStockByVariant}) {
  const vAbierta = ProductVariant(
    id: '10',
    productId: '1',
    sku: 'GOR-PLA-ABI-001',
    label: 'Abierta',
  );
  const vCerrada = ProductVariant(
    id: '11',
    productId: '1',
    sku: 'GOR-PLA-CER-002',
    label: 'Cerrada',
  );
  return InventoryItem(
    product: Product(
      id: '1',
      categoryId: '1',
      sku: 'GOR-PLA-001',
      name: 'Gorras Planas',
      baseUnit: 'pza',
      variants: const [vAbierta, vCerrada],
      trackStockByVariant: trackStockByVariant,
    ),
    categoryName: 'Accesorios',
    warehouseStock: Quantity.fromInt(100),
    salesStock: Quantity.fromInt(40),
    hasPointStock: true,
    baseWarehouseStock: Quantity.fromInt(65),
    baseSalesStock: Quantity.fromInt(10),
    variantStocks: {
      '10': VariantStockBalance(
        warehouseStock: Quantity.fromInt(20),
        salesStock: Quantity.fromInt(12),
      ),
      '11': VariantStockBalance(
        warehouseStock: Quantity.fromInt(15),
        salesStock: Quantity.fromInt(18),
      ),
    },
  );
}

void main() {
  testWidgets(
    'InventoryDetailSheet pide confirmar y activa Existencias por variante al surtir una variante si estaba desactivado',
    (tester) async {
      tester.view.physicalSize = const Size(1024, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var toggledTo = false;
      MovementType? openedType;
      ProductVariant? openedVariant;

      final item = _buildSampleItem(trackStockByVariant: false);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showInventoryDetailSheet(
                    context: context,
                    item: item,
                    canOperate: true,
                    onQuickMovement: (type, variant) {
                      openedType = type;
                      openedVariant = variant;
                    },
                    onAllocateToVariant: (_) {},
                    onToggleTrackStockByVariant: (enabled) async {
                      toggledTo = enabled;
                      return null;
                    },
                  ),
                  child: const Text('Abrir detalle'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir detalle'));
      await tester.pumpAndSettle();

      expect(find.text('Existencias por variante'), findsOneWidget);
      expect(find.textContaining('Desactivado'), findsOneWidget);

      // Toca "Surtir" en la primera variante (Abierta).
      await tester.tap(find.widgetWithText(ActionChip, 'Surtir').first);
      await tester.pumpAndSettle();

      expect(find.text('Activar existencias por variante'), findsOneWidget);
      await tester.tap(find.text('Activar y continuar'));
      await tester.pumpAndSettle();

      expect(toggledTo, isTrue);
      expect(openedType, MovementType.transferToSales);
      expect(openedVariant?.label, 'Abierta');
    },
  );

  testWidgets(
    'MovementBottomSheet muestra el saldo propio de la variante y ofrece origen Bodega variante o Bodega General al surtir',
    (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final item = _buildSampleItem(trackStockByVariant: true);
      final abierta = item.product.variants.first;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showMovementBottomSheet(
                    context: context,
                    servicePointId: '1',
                    item: item,
                    type: MovementType.transferToSales,
                    people: const [],
                    initialVariant: abierta,
                    onSubmit: (_) async => null,
                    onAllocateFromGeneral: (_) async => null,
                  ),
                  child: const Text('Abrir surtir'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir surtir'));
      await tester.pumpAndSettle();

      // La cabecera muestra el saldo propio de Abierta (20 / 12), no el total (100 / 40).
      expect(
        find.textContaining(
          'Gorras Planas (Abierta) · Bodega: 20 · Venta: 12 pza',
        ),
        findsOneWidget,
      );
      expect(find.text('Origen del surtido'), findsOneWidget);
      expect(find.text('Bodega Abierta (20)'), findsOneWidget);
      expect(find.text('Bodega General (65)'), findsOneWidget);
    },
  );

  testWidgets(
    'ProductPackagesSheet incorpora la presentación capturada si se pulsa Guardar directamente',
    (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      List<ProductPackage>? savedPackages;
      const product = Product(
        id: '1',
        categoryId: '1',
        sku: 'LEN-001',
        name: 'Lentes',
        baseUnit: 'pza',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showProductPackagesSheet(
                    context: context,
                    product: product,
                    catalogPackages: const [Package(id: '7', name: 'Caja')],
                    onSave: (packages) async {
                      savedPackages = packages;
                      return null;
                    },
                  ),
                  child: const Text('Abrir presentaciones'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir presentaciones'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Caja').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Cantidad'),
        '12',
      );
      await tester.tap(find.text('Guardar presentaciones'));
      await tester.pumpAndSettle();

      expect(savedPackages, isNotNull);
      expect(savedPackages, hasLength(1));
      expect(savedPackages!.single.packageId, '7');
      expect(savedPackages!.single.quantityPerPackage, Quantity.fromInt(12));
    },
  );

  testWidgets(
    'SaleAddToCartDialog permite agregar múltiples variantes sin cerrar y usa respaldo General',
    (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final vCoca = ProductVariant(
        id: '20',
        productId: '2',
        sku: 'REF-COC-001',
        label: 'Coca',
        salePrice: Money.parse('25.00'),
      );
      final vManzana = ProductVariant(
        id: '21',
        productId: '2',
        sku: 'REF-MAN-002',
        label: 'Manzana',
        salePrice: Money.parse('22.00'),
      );
      final item = InventoryItem(
        product: Product(
          id: '2',
          categoryId: '1',
          sku: 'REF-001',
          name: 'Refresco',
          baseUnit: 'pza',
          variants: [vCoca, vManzana],
          trackStockByVariant: true,
        ),
        categoryName: 'Bebidas',
        warehouseStock: Quantity.zero,
        salesStock: Quantity.fromInt(15),
        hasPointStock: true,
        baseWarehouseStock: Quantity.zero,
        baseSalesStock: Quantity.fromInt(10),
        variantStocks: {
          '20': VariantStockBalance(
            warehouseStock: Quantity.zero,
            salesStock: Quantity.fromInt(5),
          ),
        },
      );

      final cartCubit = SaleCartCubit()..bindServicePoint('1');
      addTearDown(cartCubit.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showSaleAddToCartDialog(
                    context: context,
                    cartCubit: cartCubit,
                    item: item,
                  ),
                  child: const Text('Abrir modal'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir modal'));
      await tester.pumpAndSettle();

      // Selecciona y agrega Coca sin cerrar el modal.
      await tester.tap(find.text('Coca'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agregar y seguir eligiendo'));
      await tester.pumpAndSettle();
      expect(find.text('Listo'), findsOneWidget);
      expect(find.text('1× Coca'), findsOneWidget);

      // Selecciona Manzana (sin stock propio -> usa General) y agrega cerrando.
      await tester.tap(find.textContaining('Manzana'));
      await tester.pumpAndSettle();
      expect(find.textContaining('desde stock General'), findsOneWidget);

      await tester.tap(find.text('Agregar y cerrar'));
      await tester.pumpAndSettle();

      expect(cartCubit.state.lines, hasLength(2));
      expect(cartCubit.state.total, Money.parse('47.00'));
    },
  );
}
