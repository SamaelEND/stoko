import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/inventory_item.dart';
import 'package:stoko/features/sales/presentation/cubit/sale_cart_cubit.dart';

InventoryItem _item({
  String id = '1',
  String name = 'Coca-Cola 600ml',
  String baseUnit = 'pza',
  bool allowDecimals = false,
  Money? price,
  bool withPrice = true,
  int salesStock = 5,
  int warehouseStock = 0,
}) {
  return InventoryItem(
    product: Product(
      id: id,
      categoryId: '1',
      name: name,
      baseUnit: baseUnit,
      allowDecimals: allowDecimals,
      salePrice: withPrice ? (price ?? Money.parse('30.00')) : null,
    ),
    categoryName: 'Refrescos',
    warehouseStock: Quantity.fromInt(warehouseStock),
    salesStock: Quantity.fromInt(salesStock),
    hasPointStock: true,
  );
}

void main() {
  late SaleCartCubit cubit;

  setUp(() {
    cubit = SaleCartCubit()..bindServicePoint('1');
  });

  tearDown(() async {
    await cubit.close();
  });

  test('agrega, fusiona cantidades y calcula total con Money exacto', () {
    final soda = _item();
    final tamales = _item(
      id: '2',
      name: 'Tamales',
      baseUnit: 'kg',
      allowDecimals: true,
      price: Money.parse('85.50'),
      salesStock: 3,
    );

    expect(cubit.addItemText(soda, '2'), isNull);
    expect(cubit.addItemText(soda, '1'), isNull);
    expect(cubit.addItemText(tamales, '1.25'), isNull);

    final state = cubit.state;
    expect(state.itemCount, 2);
    expect(state.lineFor('1')!.quantity, Quantity.fromInt(3));
    expect(state.lineFor('2')!.quantity, Quantity.parse('1.25'));
    expect(state.total, Money.parse('196.88'));
    expect(state.canCheckout, isTrue);
  });

  test(
    'rechaza cantidad inválida, decimales no permitidos y stock excedido',
    () {
      final soda = _item(salesStock: 2);
      expect(cubit.addItemText(soda, 'abc'), isNotNull);
      expect(cubit.addItemText(soda, '0'), isNotNull);
      expect(cubit.addItemText(soda, '1.5'), isNotNull);
      expect(cubit.addItemText(soda, '3'), contains('disponibles en Venta'));
      expect(cubit.state.isEmpty, isTrue);

      expect(cubit.addItemText(soda, '2'), isNull);
      expect(cubit.addItemText(soda, '1'), contains('disponibles en Venta'));
      expect(
        cubit.addItemText(_item(withPrice: false), '1'),
        contains('precio'),
      );
      expect(cubit.state.itemCount, 1);
    },
  );

  test(
    'incrementa, disminuye, elimina y marca stock insuficiente al sincronizar',
    () {
      final soda = _item(salesStock: 3);
      cubit.addItemText(soda, '2');

      expect(cubit.increment('1'), isNull);
      expect(cubit.state.lineFor('1')!.quantity, Quantity.fromInt(3));
      expect(cubit.increment('1'), contains('disponibles en Venta'));

      expect(cubit.decrement('1'), isNull);
      expect(cubit.state.lineFor('1')!.quantity, Quantity.fromInt(2));

      cubit.syncInventory([_item(salesStock: 1)], servicePointId: '1');
      expect(cubit.state.lineFor('1')!.hasInsufficientStock, isTrue);
      expect(cubit.state.canCheckout, isFalse);

      cubit.removeItem('1');
      expect(cubit.state.isEmpty, isTrue);
    },
  );

  test('cambiar de punto vacía el carrito y clear conserva el punto', () {
    cubit.addItemText(_item(), '1');
    cubit.selectPerson('7');
    expect(cubit.state.personId, '7');

    cubit.clear();
    expect(cubit.state.isEmpty, isTrue);
    expect(cubit.state.servicePointId, '1');
    expect(cubit.state.personId, isNull);

    cubit.addItemText(_item(), '1');
    cubit.bindServicePoint('2');
    expect(cubit.state.isEmpty, isTrue);
    expect(cubit.state.servicePointId, '2');
  });

  test(
    'permite exceder Venta si alcanza con Bodega y marca usesWarehouseStock',
    () {
      final soda = _item(salesStock: 2, warehouseStock: 5);
      expect(cubit.addItemText(soda, '4'), isNull);
      final line = cubit.state.lineFor('1')!;
      expect(line.usesWarehouseStock, isTrue);
      expect(line.warehouseShortfall, Quantity.fromInt(2));
      expect(line.hasInsufficientStock, isFalse);

      // Exceder Venta + Bodega (2 + 5 = 7) sí se rechaza.
      expect(
        cubit.addItemText(soda, '4'),
        contains('Existencias insuficientes'),
      );
    },
  );
}
