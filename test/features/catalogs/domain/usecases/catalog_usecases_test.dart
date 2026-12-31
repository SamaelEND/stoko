import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/domain/entities/category.dart';
import 'package:stoko/features/catalogs/domain/entities/person.dart';
import 'package:stoko/features/catalogs/domain/entities/product.dart';
import 'package:stoko/features/catalogs/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/catalogs/domain/usecases/category_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/person_usecases.dart';
import 'package:stoko/features/catalogs/domain/usecases/product_usecases.dart';

class _MockCatalogsRepository extends Mock implements CatalogsRepository {}

void main() {
  late _MockCatalogsRepository repository;

  setUpAll(() {
    registerFallbackValue(const CreateCategoryParams(name: 'Fallback'));
    registerFallbackValue(
      const CreateProductParams(
        categoryId: 1,
        name: 'Fallback',
        baseUnit: 'pza',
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
      'recorta espacios y delega al repositorio al crear categoría',
      () async {
        final useCase = CreateCategoryUseCase(repository);
        const expected = Category(id: 1, code: 'REF-001', name: 'Refrescos');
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
      },
    );
  });

  group('ProductUseCases', () {
    test('rechaza empaque incompleto (nombre sin cantidad)', () async {
      final useCase = CreateProductUseCase(repository);

      final result = await useCase(
        const CreateProductParams(
          categoryId: 1,
          name: 'Coca-Cola 600ml',
          baseUnit: 'pza',
          packageName: 'Caja',
        ),
      );

      expect(result, isA<FailureResult<Product>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
      verifyNever(() => repository.createProduct(any()));
    });

    test('rechaza empaque decimal cuando allowDecimals es false', () async {
      final useCase = CreateProductUseCase(repository);

      final result = await useCase(
        CreateProductParams(
          categoryId: 1,
          name: 'Refresco',
          baseUnit: 'pza',
          allowDecimals: false,
          packageName: 'Caja',
          quantityPerPackage: Quantity.parse('24.5'),
        ),
      );

      expect(result, isA<FailureResult<Product>>());
      expect((result as FailureResult).failure, isA<ValidationFailure>());
      verifyNever(() => repository.createProduct(any()));
    });

    test('permite empaque decimal cuando allowDecimals es true', () async {
      final useCase = CreateProductUseCase(repository);
      final qty = Quantity.parse('2.5');
      final expected = Product(
        id: 10,
        categoryId: 2,
        name: 'Tortillas',
        baseUnit: 'kg',
        allowDecimals: true,
        packageName: 'Paquete',
        quantityPerPackage: qty,
      );
      when(() => repository.createProduct(any()))
          .thenAnswer((_) async => Success(expected));

      final result = await useCase(
        CreateProductParams(
          categoryId: 2,
          name: '  Tortillas ',
          baseUnit: ' kg ',
          allowDecimals: true,
          packageName: ' Paquete ',
          quantityPerPackage: qty,
        ),
      );

      expect(result, isA<Success<Product>>());
      expect((result as Success<Product>).value, expected);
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
