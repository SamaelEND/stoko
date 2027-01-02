import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/inventory/domain/entities/package.dart';
import 'package:stoko/features/people/domain/entities/person.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/category_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/package_usecases.dart';
import 'package:stoko/features/people/domain/usecases/person_usecases.dart';
import 'package:stoko/features/inventory/domain/usecases/product_usecases.dart';

class _MockCatalogsRepository extends Mock implements CatalogsRepository {}

void main() {
  late _MockCatalogsRepository repository;

  setUpAll(() {
    registerFallbackValue(const CreateCategoryParams(name: 'Fallback'));
    registerFallbackValue(
      const UpdateCategoryParams(
        id: '1',
        code: 'FAL-001',
        name: 'Fallback',
        isActive: true,
      ),
    );
    registerFallbackValue(const CreatePackageParams(name: 'Fallback'));
    registerFallbackValue(
      const UpdatePackageParams(id: '1', name: 'Fallback', isActive: true),
    );
    registerFallbackValue(
      const CreateProductParams(
        categoryId: '1',
        name: 'Fallback',
        baseUnit: 'pza',
      ),
    );
    registerFallbackValue(
      const UpdateProductParams(
        id: '1',
        categoryId: '1',
        name: 'Fallback',
        baseUnit: 'pza',
        allowDecimals: false,
        isActive: true,
      ),
    );
    registerFallbackValue(const UpdateProductSalePriceParams(id: '1'));
    registerFallbackValue(
      const UpdateProductPackagesParams(
        productId: '1',
        allowDecimals: false,
        packages: [],
      ),
    );
    registerFallbackValue(const CreatePersonParams(name: 'Fallback'));
  });

  setUp(() {
    repository = _MockCatalogsRepository();
  });

  group('CategoryUseCases', () {
    test('rechaza categoría con nombre vacío o solo espacios', () async {
      final useCase = CreateCategoryUseCase(repository);

      final result = await useCase(const CreateCategoryParams(name: '   '));

      expect(result, isA<FailureResult<Category>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
      verifyNever(() => repository.createCategory(any()));
    });

    test(
      'recorta espacios y delega al repositorio con descripción normalizada',
      () async {
        final useCase = CreateCategoryUseCase(repository);
        const expected = Category(
          id: '1',
          code: 'REF-001',
          name: 'Refrescos',
          description: 'Bebidas frías',
        );
        when(
          () => repository.createCategory(
            const CreateCategoryParams(name: 'Refrescos'),
          ),
        ).thenAnswer((_) async => const Success(expected));

        final result = await useCase(
          const CreateCategoryParams(name: '  Refrescos  '),
        );

        expect(result, isA<Success<Category>>());
        expect((result as Success<Category>).value, expected);

        when(
          () => repository.createCategory(
            const CreateCategoryParams(
              name: 'Jugos',
              description: 'Bebidas de fruta',
            ),
          ),
        ).thenAnswer(
          (_) async => const Success(
            Category(
              id: '2',
              code: 'JUG-001',
              name: 'Jugos',
              description: 'Bebidas de fruta',
            ),
          ),
        );
        final withDescription = await useCase(
          const CreateCategoryParams(
            name: ' Jugos ',
            description: '  Bebidas de fruta  ',
          ),
        );
        expect(withDescription, isA<Success<Category>>());
      },
    );
  });

  group('PackageUseCases', () {
    test(
      'rechaza presentación con nombre vacío o descripción muy larga',
      () async {
        final useCase = CreatePackageUseCase(repository);

        final emptyResult = await useCase(
          const CreatePackageParams(name: '  '),
        );
        expect(emptyResult, isA<FailureResult<Package>>());

        final longResult = await useCase(
          CreatePackageParams(name: 'Caja', description: 'x' * 121),
        );
        expect(longResult, isA<FailureResult<Package>>());
        verifyNever(() => repository.createPackage(any()));
      },
    );

    test('normaliza nombre a Title Case y recorta descripción', () async {
      final useCase = CreatePackageUseCase(repository);
      when(
        () => repository.createPackage(
          const CreatePackageParams(
            name: 'Caja Grande',
            description: 'Contenedor grande',
          ),
        ),
      ).thenAnswer(
        (_) async => const Success(
          Package(
            id: '1',
            name: 'Caja Grande',
            description: 'Contenedor grande',
          ),
        ),
      );

      final result = await useCase(
        const CreatePackageParams(
          name: '  caja grande ',
          description: '  Contenedor grande ',
        ),
      );

      expect(result, isA<Success<Package>>());
      verify(
        () => repository.createPackage(
          const CreatePackageParams(
            name: 'Caja Grande',
            description: 'Contenedor grande',
          ),
        ),
      ).called(1);
    });
  });

  group('ProductUseCases', () {
    test('rechaza producto sin nombre o unidad base', () async {
      final useCase = CreateProductUseCase(repository);

      final result = await useCase(
        const CreateProductParams(
          categoryId: '1',
          name: '   ',
          baseUnit: 'pza',
        ),
      );

      expect(result, isA<FailureResult<Product>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
      verifyNever(() => repository.createProduct(any()));
    });

    test('normaliza nombre y unidad al crear producto', () async {
      final useCase = CreateProductUseCase(repository);
      const expected = Product(
        id: '10',
        categoryId: '2',
        name: 'Tortillas',
        baseUnit: 'kg',
        allowDecimals: true,
      );
      when(
        () => repository.createProduct(
          const CreateProductParams(
            categoryId: '2',
            name: 'Tortillas',
            baseUnit: 'kg',
            allowDecimals: true,
          ),
        ),
      ).thenAnswer((_) async => const Success(expected));

      final result = await useCase(
        const CreateProductParams(
          categoryId: '2',
          name: '  Tortillas ',
          baseUnit: ' kg ',
          allowDecimals: true,
        ),
      );

      expect(result, isA<Success<Product>>());
      expect((result as Success<Product>).value, expected);
    });

    test('rechaza precio de venta negativo y permite quitarlo', () async {
      final useCase = UpdateProductSalePriceUseCase(repository);

      final negative = await useCase(
        UpdateProductSalePriceParams(id: '1', salePrice: Money.parse('-1')),
      );
      expect(negative, isA<FailureResult<Product>>());
      verifyNever(() => repository.updateProductSalePrice(any()));

      when(
        () => repository.updateProductSalePrice(
          const UpdateProductSalePriceParams(id: '1'),
        ),
      ).thenAnswer(
        (_) async => const Success(
          Product(id: '1', categoryId: '1', name: 'Agua', baseUnit: 'pza'),
        ),
      );
      final cleared = await useCase(
        const UpdateProductSalePriceParams(id: '1'),
      );
      expect(cleared, isA<Success<Product>>());
    });

    test('valida presentaciones duplicadas, cantidad y decimales', () async {
      final useCase = UpdateProductPackagesUseCase(repository);

      // Misma presentación con la misma cantidad se rechaza.
      final duplicate = await useCase(
        UpdateProductPackagesParams(
          productId: '1',
          allowDecimals: false,
          packages: [
            ProductPackage(
              packageId: '1',
              name: 'Caja',
              quantityPerPackage: Quantity.fromInt(24),
            ),
            ProductPackage(
              packageId: '1',
              name: 'Caja',
              quantityPerPackage: Quantity.fromInt(24),
            ),
          ],
        ),
      );
      expect(duplicate, isA<FailureResult<Product>>());

      final decimal = await useCase(
        UpdateProductPackagesParams(
          productId: '1',
          allowDecimals: false,
          packages: [
            ProductPackage(
              packageId: '1',
              name: 'Caja',
              quantityPerPackage: Quantity.parse('2.5'),
            ),
          ],
        ),
      );
      expect(decimal, isA<FailureResult<Product>>());
      verifyNever(() => repository.updateProductPackages(any()));

      // Misma presentación con distinta cantidad (ej. Caja 24 y Caja 12) sí se permite.
      when(() => repository.updateProductPackages(any())).thenAnswer(
        (_) async => Success(
          Product(
            id: '1',
            categoryId: '1',
            name: 'Refresco',
            baseUnit: 'pza',
            packages: [
              ProductPackage(
                productId: '1',
                packageId: '1',
                name: 'Caja',
                quantityPerPackage: Quantity.fromInt(24),
              ),
              ProductPackage(
                productId: '1',
                packageId: '1',
                name: 'Caja',
                quantityPerPackage: Quantity.fromInt(12),
              ),
            ],
          ),
        ),
      );
      final distinctQuantities = await useCase(
        UpdateProductPackagesParams(
          productId: '1',
          allowDecimals: false,
          packages: [
            ProductPackage(
              packageId: '1',
              name: 'Caja',
              quantityPerPackage: Quantity.fromInt(24),
            ),
            ProductPackage(
              packageId: '1',
              name: 'Caja',
              quantityPerPackage: Quantity.fromInt(12),
            ),
          ],
        ),
      );
      expect(distinctQuantities, isA<Success<Product>>());
    });
  });

  group('PersonUseCases', () {
    test('rechaza persona con nombre vacío', () async {
      final useCase = CreatePersonUseCase(repository);

      final result = await useCase(const CreatePersonParams(name: ''));

      expect(result, isA<FailureResult<Person>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
      verifyNever(() => repository.createPerson(any()));
    });
  });
}
