import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stoko/core/theme/app_theme.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/sale_cart_line.dart';
import 'package:stoko/features/inventory/presentation/widgets/sale_cart_line_tile.dart';

SaleCartLine _line({
  String name = 'Coca-Cola 600ml',
  String baseUnit = 'pza',
  bool allowDecimals = false,
  Quantity? quantity,
  Quantity? availableStock,
}) {
  return SaleCartLine(
    product: Product(
      id: 1,
      categoryId: 1,
      name: name,
      baseUnit: baseUnit,
      allowDecimals: allowDecimals,
      salePrice: Money.parse('30.00'),
    ),
    categoryName: 'Refrescos',
    quantity: quantity ?? Quantity.fromInt(2),
    unitPrice: Money.parse('30.00'),
    availableStock: availableStock ?? Quantity.fromInt(5),
  );
}

Widget _app({
  required SaleCartLine line,
  VoidCallback? onIncrement,
  VoidCallback? onDecrement,
  VoidCallback? onRemove,
  bool enabled = true,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: SaleCartLineTile(
        line: line,
        enabled: enabled,
        onIncrement: onIncrement ?? () {},
        onDecrement: onDecrement ?? () {},
        onRemove: onRemove ?? () {},
      ),
    ),
  );
}

void main() {
  testWidgets('muestra inicial, nombre, precio unitario, subtotal y cantidad', (
    tester,
  ) async {
    var incremented = 0;
    var decremented = 0;
    var removed = 0;
    await tester.pumpWidget(
      _app(
        line: _line(),
        onIncrement: () => incremented++,
        onDecrement: () => decremented++,
        onRemove: () => removed++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('C'), findsOneWidget);
    expect(find.text('Coca-Cola 600ml'), findsOneWidget);
    expect(find.text('\$30.00 / pza'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('\$60.00'), findsOneWidget);
    expect(find.text('2 pza'), findsOneWidget);

    // Tarjeta individual: eliminar arriba derecha, subtotal abajo izquierda
    // y stepper abajo derecha.
    expect(find.byType(Card), findsOneWidget);
    final deleteCenter = tester.getCenter(find.byTooltip('Quitar del carrito'));
    final plusCenter = tester.getCenter(find.byTooltip('Aumentar cantidad'));
    final nameCenter = tester.getCenter(find.text('Coca-Cola 600ml'));
    final subtotalCenter = tester.getCenter(find.text('Subtotal'));
    expect(deleteCenter.dy, lessThan(plusCenter.dy));
    expect(deleteCenter.dx, greaterThan(nameCenter.dx));
    expect(subtotalCenter.dy, greaterThan(nameCenter.dy));
    expect(subtotalCenter.dx, lessThan(plusCenter.dx));

    await tester.tap(find.byTooltip('Aumentar cantidad'));
    await tester.tap(find.byTooltip('Disminuir cantidad'));
    await tester.tap(find.byTooltip('Quitar del carrito'));
    expect(incremented, 1);
    expect(decremented, 1);
    expect(removed, 1);
  });

  testWidgets('usa inicial de respaldo y muestra aviso de stock insuficiente', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        line: _line(
          name: '   ',
          quantity: Quantity.parse('1.5'),
          availableStock: Quantity.fromInt(1),
          allowDecimals: true,
          baseUnit: 'kg',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('?'), findsOneWidget);
    expect(find.text('\$45.00'), findsOneWidget);
    expect(find.textContaining('Stock insuficiente en Venta'), findsOneWidget);
    expect(find.byTooltip('Disminuir cantidad'), findsOneWidget);
  });
}
