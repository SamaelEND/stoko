import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/entities/movement.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/point_stock.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';

class _MockInventoryRepository extends Mock implements InventoryRepository {}

void main() {
  late _MockInventoryRepository repository;
  late RegisterMovementUseCase registerUseCase;
  late RegisterSaleUseCase registerSaleUseCase;
  late RegisterPhysicalCountUseCase physicalCountUseCase;

  final soda = Product(
    id: '1',
    categoryId: '1',
    name: 'Coca-Cola 600ml',
    baseUnit: 'pza',
    allowDecimals: false,
    packages: [
      ProductPackage(
        packageId: '1',
        name: 'Caja',
        quantityPerPackage: Quantity.fromInt(24),
      ),
    ],
  );
  final tortillas = Product(
    id: '2',
    categoryId: '1',
    name: 'Tortillas',
    baseUnit: 'kg',
    allowDecimals: true,
  );

  setUpAll(() {
    registerFallbackValue(
      RecordMovementParams(
        servicePointId: '1',
        productId: '1',
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantity: Quantity.fromInt(1),
        createdAt: DateTime(2026),
      ),
    );
    registerFallbackValue(
      RecordSaleParams(
        servicePointId: '1',
        lines: [
          RecordSaleLineParams(
            productId: '1',
            quantity: Quantity.fromInt(1),
            totalCost: Money.parse('10.00'),
          ),
        ],
        createdAt: DateTime(2026),
      ),
    );
  });

  setUp(() {
    repository = _MockInventoryRepository();
    registerUseCase = RegisterMovementUseCase(repository);
    registerSaleUseCase = RegisterSaleUseCase(repository);
    physicalCountUseCase = RegisterPhysicalCountUseCase(repository);
  });

  group('RegisterMovementUseCase', () {
    test('convierte empaques a unidad base con aritmética exacta (4 cajas = 96 pza)', () async {
      final expected = Movement(
        id: '10',
        servicePointId: '1',
        productId: soda.id,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantity: Quantity.fromInt(96),
        totalCost: Money.parse('960.50'),
        createdAt: DateTime(2026, 12, 10),
      );
      when(() => repository.recordMovement(any()))
          .thenAnswer((_) async => Success(expected));

      final result = await registerUseCase(
        RegisterMovementRequest(
          servicePointId: '1',
          product: soda,
          type: MovementType.purchase,
          zone: StockZone.warehouse,
          inputQuantity: Quantity.fromInt(4),
          usePackage: true,
          totalCost: Money.parse('960.50'),
          createdAt: DateTime(2026, 12, 10),
        ),
      );

      expect(result, isA<Success<Movement>>());
      final captured =
          verify(() => repository.recordMovement(captureAny())).captured.single
              as RecordMovementParams;
      expect(captured.quantity, Quantity.fromInt(96));
      expect(captured.totalCost, Money.parse('960.50'));
    });

    test('usa la presentación seleccionada cuando el producto tiene múltiples empaques', () async {
      final multiPackSoda = Product(
        id: '3',
        categoryId: '1',
        name: 'Refresco',
        baseUnit: 'pza',
        packages: [
          ProductPackage(
            id: '1',
            packageId: '1',
            name: 'Caja 24',
            quantityPerPackage: Quantity.fromInt(24),
          ),
          ProductPackage(
            id: '2',
            packageId: '2',
            name: 'Reja 8',
            quantityPerPackage: Quantity.fromInt(8),
          ),
        ],
      );
      when(
        () => repository.getProductStock(
          servicePointId: '1',
          productId: multiPackSoda.id,
        ),
      ).thenAnswer(
        (_) async => Success(
          PointStock(
            id: '1',
            servicePointId: '1',
            productId: multiPackSoda.id,
            warehouseStock: Quantity.fromInt(48),
            salesStock: Quantity.zero,
          ),
        ),
      );
      when(() => repository.recordMovement(any())).thenAnswer(
        (_) async => Success(
          Movement(
            id: '11',
            servicePointId: '1',
            productId: multiPackSoda.id,
            type: MovementType.transferToSales,
            zone: StockZone.sales,
            quantity: Quantity.fromInt(24),
            createdAt: DateTime(2026, 12, 10),
          ),
        ),
      );

      final result = await registerUseCase(
        RegisterMovementRequest(
          servicePointId: '1',
          product: multiPackSoda,
          type: MovementType.transferToSales,
          zone: StockZone.sales,
          inputQuantity: Quantity.fromInt(3),
          usePackage: true,
          selectedPackage: multiPackSoda.packages[1],
          createdAt: DateTime(2026, 12, 10),
        ),
      );

      expect(result, isA<Success<Movement>>());
      final captured =
          verify(() => repository.recordMovement(captureAny())).captured.single
              as RecordMovementParams;
      expect(captured.quantity, Quantity.fromInt(24));
    });

    test('rechaza decimales cuando el producto no los permite', () async {
      final result = await registerUseCase(
        RegisterMovementRequest(
          servicePointId: '1',
          product: soda,
          type: MovementType.purchase,
          zone: StockZone.warehouse,
          inputQuantity: Quantity.parse('1.5'),
          createdAt: DateTime(2026),
        ),
      );

      expect(result, isA<FailureResult<Movement>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
      verifyNever(() => repository.recordMovement(any()));
    });

    test('exige motivo obligatorio en ajuste manual', () async {
      final result = await registerUseCase(
        RegisterMovementRequest(
          servicePointId: '1',
          product: tortillas,
          type: MovementType.adjustment,
          zone: StockZone.warehouse,
          inputQuantity: Quantity.parse('0.5'),
          note: '   ',
          createdAt: DateTime(2026),
        ),
      );

      expect(result, isA<FailureResult<Movement>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
    });

    test('rechaza traspaso o venta cuando no hay stock suficiente en la zona origen', () async {
      when(
        () =>
            repository.getProductStock(servicePointId: '1', productId: soda.id),
      ).thenAnswer(
        (_) async => Success(
          PointStock(
            id: '1',
            servicePointId: '1',
            productId: soda.id,
            warehouseStock: Quantity.fromInt(10),
            salesStock: Quantity.fromInt(2),
          ),
        ),
      );

      final result = await registerUseCase(
        RegisterMovementRequest(
          servicePointId: '1',
          product: soda,
          type: MovementType.transferToSales,
          zone: StockZone.sales,
          inputQuantity: Quantity.fromInt(12),
          createdAt: DateTime(2026),
        ),
      );

      expect(result, isA<FailureResult<Movement>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
      verifyNever(() => repository.recordMovement(any()));
    });
  });

  group('RegisterSaleUseCase', () {
    test(
      'valida stock agregado y calcula subtotales exactos por línea',
      () async {
        when(
          () => repository.getProductStock(
            servicePointId: '1',
            productId: soda.id,
          ),
        ).thenAnswer(
          (_) async => Success(
            PointStock(
              id: '1',
              servicePointId: '1',
              productId: soda.id,
              warehouseStock: Quantity.zero,
              salesStock: Quantity.fromInt(5),
            ),
          ),
        );
        when(
          () => repository.getProductStock(
            servicePointId: '1',
            productId: tortillas.id,
          ),
        ).thenAnswer(
          (_) async => Success(
            PointStock(
              id: '2',
              servicePointId: '1',
              productId: tortillas.id,
              warehouseStock: Quantity.zero,
              salesStock: Quantity.parse('2'),
            ),
          ),
        );
        final movement = Movement(
          id: '1',
          servicePointId: '1',
          productId: soda.id,
          type: MovementType.sale,
          zone: StockZone.sales,
          quantity: Quantity.fromInt(2),
          totalCost: Money.parse('30.00'),
          createdAt: DateTime(2026),
        );
        when(() => repository.recordSale(any()))
            .thenAnswer((_) async => Success([movement]));

        final result = await registerSaleUseCase(
          RegisterSaleRequest(
            servicePointId: '1',
            personId: '7',
            lines: [
              RegisterSaleLineRequest(
                product: soda,
                quantity: Quantity.fromInt(1),
                unitPrice: Money.parse('15.00'),
              ),
              RegisterSaleLineRequest(
                product: soda,
                quantity: Quantity.fromInt(1),
                unitPrice: Money.parse('15.00'),
              ),
              RegisterSaleLineRequest(
                product: tortillas,
                quantity: Quantity.parse('1.25'),
                unitPrice: Money.parse('20.00'),
              ),
            ],
            note: '  Mostrador  ',
            createdAt: DateTime(2026),
          ),
        );

        expect(result, isA<Success<List<Movement>>>());
        final captured =
            verify(() => repository.recordSale(captureAny())).captured.single
                as RecordSaleParams;
        expect(captured.personId, '7');
        expect(captured.note, 'Mostrador');
        expect(captured.lines, hasLength(3));
        expect(captured.lines[2].quantity, Quantity.parse('1.25'));
        expect(captured.lines[2].totalCost, Money.parse('25.00'));
      },
    );

    test(
      'rechaza venta si el stock agregado en Venta es insuficiente',
      () async {
        when(
          () => repository.getProductStock(
            servicePointId: '1',
            productId: soda.id,
          ),
        ).thenAnswer(
          (_) async => Success(
            PointStock(
              id: '1',
              servicePointId: '1',
              productId: soda.id,
              warehouseStock: Quantity.zero,
              salesStock: Quantity.fromInt(2),
            ),
          ),
        );

        final result = await registerSaleUseCase(
          RegisterSaleRequest(
            servicePointId: '1',
            lines: [
              RegisterSaleLineRequest(
                product: soda,
                quantity: Quantity.fromInt(2),
                unitPrice: Money.parse('15.00'),
              ),
              RegisterSaleLineRequest(
                product: soda,
                quantity: Quantity.fromInt(1),
                unitPrice: Money.parse('15.00'),
              ),
            ],
            createdAt: DateTime(2026),
          ),
        );

        expect(result, isA<FailureResult<List<Movement>>>());
        verifyNever(() => repository.recordSale(any()));
      },
    );

    test(
      'rechaza carrito vacío y cantidades decimales no permitidas',
      () async {
        final empty = await registerSaleUseCase(
          RegisterSaleRequest(
            servicePointId: '1',
            lines: const [],
            createdAt: DateTime(2026),
          ),
        );
        expect(empty, isA<FailureResult<List<Movement>>>());

        final decimals = await registerSaleUseCase(
          RegisterSaleRequest(
            servicePointId: '1',
            lines: [
              RegisterSaleLineRequest(
                product: soda,
                quantity: Quantity.parse('1.5'),
                unitPrice: Money.parse('15.00'),
              ),
            ],
            createdAt: DateTime(2026),
          ),
        );
        expect(decimals, isA<FailureResult<List<Movement>>>());
        verifyNever(() => repository.recordSale(any()));
      },
    );
  });

  group('RegisterPhysicalCountUseCase', () {
    test('no genera movimiento si el conteo coincide con el sistema', () async {
      when(
        () => repository.getProductStock(
          servicePointId: '1',
          productId: tortillas.id,
        ),
      ).thenAnswer(
        (_) async => Success(
          PointStock(
            id: '1',
            servicePointId: '1',
            productId: tortillas.id,
            warehouseStock: Quantity.parse('3.5'),
            salesStock: Quantity.zero,
          ),
        ),
      );

      final result = await physicalCountUseCase(
        PhysicalCountRequest(
          servicePointId: '1',
          product: tortillas,
          zone: StockZone.warehouse,
          countedQuantity: Quantity.parse('3.5'),
          createdAt: DateTime(2026),
        ),
      );

      expect(result, isA<Success<Movement?>>());
      expect((result as Success<Movement?>).value, isNull);
      verifyNever(() => repository.recordMovement(any()));
    });

    test(
      'genera MERMA cuando hay faltante y recordShortageAsWaste es true',
      () async {
        when(
          () => repository.getProductStock(
            servicePointId: '1',
            productId: soda.id,
          ),
        ).thenAnswer(
          (_) async => Success(
            PointStock(
              id: '1',
              servicePointId: '1',
              productId: soda.id,
              warehouseStock: Quantity.fromInt(20),
              salesStock: Quantity.fromInt(10),
            ),
          ),
        );
        when(() => repository.recordMovement(any())).thenAnswer(
          (_) async => Success(
            Movement(
              id: '99',
              servicePointId: '1',
              productId: soda.id,
              type: MovementType.waste,
              zone: StockZone.sales,
              quantity: Quantity.fromInt(3),
              isPositive: false,
              note: 'Conteo físico',
              createdAt: DateTime(2026),
            ),
          ),
        );

        final result = await physicalCountUseCase(
          PhysicalCountRequest(
            servicePointId: '1',
            product: soda,
            zone: StockZone.sales,
            countedQuantity: Quantity.fromInt(7),
            recordShortageAsWaste: true,
            createdAt: DateTime(2026),
          ),
        );

        expect(result, isA<Success<Movement?>>());
        final captured =
            verify(() => repository.recordMovement(captureAny()))
                    .captured
                    .single
                as RecordMovementParams;
        expect(captured.type, MovementType.waste);
        expect(captured.quantity, Quantity.fromInt(3));
        expect(captured.isPositive, isFalse);
      },
    );
  });
}
