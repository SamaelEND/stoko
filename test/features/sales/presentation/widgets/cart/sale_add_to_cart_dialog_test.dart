import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/product_variant.dart';
import 'package:stoko/features/inventory/domain/entities/variant_attribute.dart';
import 'package:stoko/features/inventory/domain/entities/inventory_item.dart';
import 'package:stoko/features/sales/presentation/cubit/sale_cart_cubit.dart';
import 'package:stoko/features/sales/presentation/widgets/cart/sale_add_to_cart_dialog.dart';
import 'package:stoko/features/sales/presentation/widgets/cart/sale_add_to_cart_layouts.dart';

InventoryItem _buildRichVariantItem() {
  final variantA = ProductVariant(
    id: '101',
    productId: '1',
    sku: 'LEN-DEP-001',
    label: 'Deportivos',
    salePrice: Money.parse('145.00'),
    isActive: true,
  );
  final variantB = ProductVariant(
    id: '102',
    productId: '1',
    sku: 'LEN-GOT-002',
    label: 'Gota',
    salePrice: Money.parse('122.00'),
    isActive: true,
  );
  final variantC = ProductVariant(
    id: '103',
    productId: '1',
    sku: 'LEN-DES-003',
    label: 'Descanso',
    salePrice: Money.parse('158.00'),
    isActive: true,
  );
  final product = Product(
    id: '1',
    sku: 'LEN-001',
    name: 'Lentes',
    categoryId: '1',
    baseUnit: 'pza',
    allowDecimals: false,
    salePrice: Money.parse('122.00'),
    trackStockByVariant: true,
    variants: [variantA, variantB, variantC],
    optionalAttributeIds: ['10', '20'],
    isActive: true,
  );
  return InventoryItem(
    product: product,
    categoryName: 'Accesorios',
    warehouseStock: Quantity.fromInt(20),
    salesStock: Quantity.fromInt(41),
    baseWarehouseStock: Quantity.fromInt(20),
    baseSalesStock: Quantity.fromInt(21),
    variantStocks: {
      '101': VariantStockBalance(
        warehouseStock: Quantity.zero,
        salesStock: Quantity.fromInt(11),
      ),
      '102': VariantStockBalance(
        warehouseStock: Quantity.zero,
        salesStock: Quantity.fromInt(9),
      ),
    },
    hasPointStock: true,
  );
}

List<VariantAttribute> _buildOptionalAttributes() {
  return const [
    VariantAttribute(
      id: '10',
      name: 'Color',
      isActive: true,
      values: [
        VariantAttributeValue(
          id: '1001',
          attributeId: '10',
          name: 'Azul',
          isActive: true,
        ),
        VariantAttributeValue(
          id: '1002',
          attributeId: '10',
          name: 'Negro',
          isActive: true,
        ),
      ],
    ),
    VariantAttribute(
      id: '20',
      name: 'Talla',
      isActive: true,
      values: [
        VariantAttributeValue(
          id: '2001',
          attributeId: '20',
          name: 'Chica',
          isActive: true,
        ),
        VariantAttributeValue(
          id: '2002',
          attributeId: '20',
          name: 'Mediana',
          isActive: true,
        ),
      ],
    ),
  ];
}

InventoryItem _buildSimpleItem() {
  final product = Product(
    id: '2',
    sku: 'AGU-001',
    name: 'Agua 1L',
    categoryId: '2',
    baseUnit: 'pza',
    allowDecimals: false,
    salePrice: Money.parse('20.00'),
    isActive: true,
  );
  return InventoryItem(
    product: product,
    categoryName: 'Bebidas',
    warehouseStock: Quantity.fromInt(5),
    salesStock: Quantity.fromInt(12),
    baseWarehouseStock: Quantity.fromInt(5),
    baseSalesStock: Quantity.fromInt(12),
    hasPointStock: true,
  );
}

Widget _buildLauncherApp({
  required SaleCartCubit cartCubit,
  required InventoryItem item,
  List<VariantAttribute> optionalAttributes = const [],
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child ?? const SizedBox.shrink(),
    ),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () => showSaleAddToCartDialog(
              context: context,
              cartCubit: cartCubit,
              item: item,
              optionalAttributes: optionalAttributes,
            ),
            child: const Text('Abrir modal'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('SaleAddToCartDialog adaptativo', () {
    testWidgets(
      'escritorio: inicia sin variante elegida, acordeón colapsado, agrega sin duplicar y cambia a Listo',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final cartCubit = SaleCartCubit();
        addTearDown(cartCubit.close);

        await tester.pumpWidget(
          _buildLauncherApp(
            cartCubit: cartCubit,
            item: _buildRichVariantItem(),
            optionalAttributes: _buildOptionalAttributes(),
          ),
        );
        await tester.tap(find.text('Abrir modal'));
        await tester.pumpAndSettle();

        expect(find.byType(SaleDesktopTwoColumnDialog), findsOneWidget);
        expect(find.text('LEN-001 · Accesorios'), findsOneWidget);
        expect(find.text('Selecciona una variante'), findsOneWidget);
        expect(find.text('Detalles opcionales'), findsOneWidget);
        // Acordeón colapsado por defecto: los chips no son visibles aún.
        expect(find.text('Azul'), findsNothing);
        // Botón principal deshabilitado hasta elegir variante.
        final initialPrimary = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Agregar al carrito'),
        );
        expect(initialPrimary.onPressed, isNull);

        // Expandir acordeón y elegir atributo opcional + variante.
        await tester.tap(find.text('Detalles opcionales'));
        await tester.pumpAndSettle();
        expect(find.text('Azul'), findsOneWidget);
        await tester.tap(find.text('Azul'));
        await tester.tap(find.text('Deportivos'));
        await tester.pumpAndSettle();

        expect(find.text('Agregar y cerrar'), findsOneWidget);
        await tester.tap(find.text('Agregar y seguir eligiendo'));
        await tester.pumpAndSettle();

        // Tras agregar: se deselecciona la variante y el botón principal pasa a Listo.
        expect(cartCubit.state.lines, hasLength(1));
        expect(find.text('En carrito de Lentes'), findsOneWidget);
        expect(find.text('Listo'), findsOneWidget);
        expect(find.text('Selecciona una variante'), findsOneWidget);

        // Pulsar Listo cierra sin duplicar la variante anterior.
        await tester.tap(find.text('Listo'));
        await tester.pumpAndSettle();

        expect(find.byType(SaleDesktopTwoColumnDialog), findsNothing);
        expect(cartCubit.state.lines, hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'escritorio: producto simple abre diálogo compacto de 1 columna',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final cartCubit = SaleCartCubit();
        addTearDown(cartCubit.close);

        await tester.pumpWidget(
          _buildLauncherApp(cartCubit: cartCubit, item: _buildSimpleItem()),
        );
        await tester.tap(find.text('Abrir modal'));
        await tester.pumpAndSettle();

        expect(find.byType(SaleDesktopTwoColumnDialog), findsNothing);
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text('Resumen de selección'), findsNothing);
        await tester.tap(find.text('Agregar'));
        await tester.pumpAndSettle();

        expect(cartCubit.state.lines, hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'móvil 360x640: sin Cancelar ni X, elige variante, agrega y soporta texto al 200% sin overflow',
      (tester) async {
        for (final scale in [1.0, 2.0]) {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final cartCubit = SaleCartCubit();
          addTearDown(cartCubit.close);

          await tester.pumpWidget(
            _buildLauncherApp(
              cartCubit: cartCubit,
              item: _buildRichVariantItem(),
              optionalAttributes: _buildOptionalAttributes(),
              textScale: scale,
            ),
          );
          await tester.tap(find.text('Abrir modal'));
          await tester.pumpAndSettle();

          expect(find.byType(SaleMobileAddToCartSheet), findsOneWidget);
          expect(find.text('Cancelar'), findsNothing);
          expect(find.byIcon(Icons.close_rounded), findsNothing);
          expect(tester.takeException(), isNull);

          await tester.ensureVisible(find.text('Deportivos'));
          await tester.tap(find.text('Deportivos'));
          await tester.pumpAndSettle();

          await tester.ensureVisible(find.text('Agregar y cerrar'));
          await tester.tap(find.text('Agregar y cerrar'));
          await tester.pumpAndSettle();
          expect(cartCubit.state.lines, hasLength(1));
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'escritorio 1280x800 con texto al 200%: 2 columnas sin overflow',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final cartCubit = SaleCartCubit();
        addTearDown(cartCubit.close);

        await tester.pumpWidget(
          _buildLauncherApp(
            cartCubit: cartCubit,
            item: _buildRichVariantItem(),
            optionalAttributes: _buildOptionalAttributes(),
            textScale: 2.0,
          ),
        );
        await tester.tap(find.text('Abrir modal'));
        await tester.pumpAndSettle();

        expect(find.byType(SaleDesktopTwoColumnDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
