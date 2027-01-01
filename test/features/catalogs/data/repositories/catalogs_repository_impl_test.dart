import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/catalogs/domain/entities/category.dart';
import 'package:stoko/features/catalogs/domain/entities/person.dart';
import 'package:stoko/features/catalogs/domain/entities/product.dart';
import 'package:stoko/features/catalogs/domain/entities/product_package.dart';
import 'package:stoko/features/catalogs/domain/repositories/catalogs_repository.dart';

void main() {
  late AppDatabase db;
  late CatalogsRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = CatalogsRepositoryImpl(db.catalogsDao);
  });

  tearDown(() async {
    await db.close();
  });

  test('crea categorías con código autogenerado incremental, normaliza y valida unicidad', () async {
    final createdResult = await repository.createCategory(
      const CreateCategoryParams(name: 'Refrescos'),
    );
    expect(createdResult, isA<Success<Category>>());
    final created = (createdResult as Success<Category>).value;
    expect(created.name, 'Refrescos');
    expect(created.code, 'REF-001');
    expect(created.isActive, isTrue);

    final secondAuto = await repository.createCategory(
      const CreateCategoryParams(name: 'Refrescos Light'),
    );
    expect((secondAuto as Success<Category>).value.code, 'REF-002');

    final manualLower = await repository.createCategory(
      const CreateCategoryParams(name: 'Jugos', code: '  jug-99 '),
    );
    expect((manualLower as Success<Category>).value.code, 'JUG-99');

    final duplicateCode = await repository.createCategory(
      const CreateCategoryParams(name: 'Néctares', code: 'jug-99'),
    );
    expect(duplicateCode, isA<FailureResult<Category>>());
    expect(
      (duplicateCode as FailureResult).failure,
      const ValidationFailure(
        'Ese código ya existe. Agrega una letra más o modifica la referencia del código.',
      ),
    );

    // Si choca el prefijo de 3 letras (REF-001), hace fallback automático a 4 letras (REFR-001).
    final fallbackFour = await repository.createCategory(
      const CreateCategoryParams(name: 'Refrescos Sin Azúcar', code: 'REF-001'),
    );
    expect((fallbackFour as Success<Category>).value.code, 'REFR-001');

    // Si el usuario ingresa solo letras en el código, se anexa el siguiente número incremental.
    final lettersOnly = await repository.createCategory(
      const CreateCategoryParams(name: 'Botanas', code: 'bot'),
    );
    expect((lettersOnly as Success<Category>).value.code, 'BOT-100');

    // Nombre duplicado (incluso en minúsculas) se rechaza claramente.
    final duplicateResult = await repository.createCategory(
      const CreateCategoryParams(name: 'refrescos'),
    );
    expect(duplicateResult, isA<FailureResult<Category>>());
    expect(
      (duplicateResult as FailureResult).failure,
      const ValidationFailure('Ya existe una categoría con ese nombre.'),
    );

    final updatedResult = await repository.updateCategory(
      UpdateCategoryParams(
        id: created.id,
        code: 'BEB-001',
        name: 'Bebidas',
        isActive: false,
      ),
    );
    expect(updatedResult, isA<Success<Category>>());
    final updated = (updatedResult as Success<Category>).value;
    expect(updated.code, 'BEB-001');
    expect(updated.name, 'Bebidas');
    expect(updated.isActive, isFalse);
  });

  test(
    'persiste y recupera cantidad por empaque con precisión exacta',
    () async {
      final category = (await repository.createCategory(
        const CreateCategoryParams(name: 'Granel'),
      ) as Success<Category>).value;

      final createdResult = await repository.createProduct(
        CreateProductParams(
          categoryId: category.id,
          name: 'Tortillas',
          baseUnit: 'kg',
          allowDecimals: true,
          packageName: 'Bolsa',
          quantityPerPackage: Quantity.parse('2.75'),
        ),
      );

      expect(createdResult, isA<Success<Product>>());
      final product = (createdResult as Success<Product>).value;
      expect(product.quantityPerPackage, Quantity.parse('2.75'));
      expect(product.hasPackage, isTrue);

      final fetched = await repository.getProducts(categoryId: category.id);
      expect(fetched, isA<Success<List<Product>>>());
      expect((fetched as Success<List<Product>>).value.single, product);
    },
  );

  test('persiste y actualiza múltiples presentaciones por producto', () async {
    final category = (await repository.createCategory(
      const CreateCategoryParams(name: 'Refrescos'),
    ) as Success<Category>).value;

    final created = (await repository.createProduct(
      CreateProductParams(
        categoryId: category.id,
        name: 'Coca-Cola 600ml',
        baseUnit: 'pza',
        packages: [
          ProductPackage(
            name: 'Caja 24',
            quantityPerPackage: Quantity.fromInt(24),
          ),
          ProductPackage(
            name: 'Caja 12',
            quantityPerPackage: Quantity.fromInt(12),
          ),
        ],
      ),
    ) as Success<Product>).value;

    expect(created.effectivePackages, hasLength(2));
    expect(created.effectivePackages[0].name, 'Caja 24');
    expect(created.effectivePackages[1].name, 'Caja 12');
    expect(created.packageName, 'Caja 24');
    expect(created.quantityPerPackage, Quantity.fromInt(24));

    final updated = (await repository.updateProduct(
      UpdateProductParams(
        id: created.id,
        categoryId: category.id,
        name: created.name,
        baseUnit: 'pza',
        allowDecimals: false,
        packages: [
          ProductPackage(
            name: 'Reja 8',
            quantityPerPackage: Quantity.fromInt(8),
          ),
        ],
        isActive: true,
      ),
    ) as Success<Product>).value;

    expect(updated.effectivePackages, hasLength(1));
    expect(updated.effectivePackages.single.name, 'Reja 8');
    expect(updated.quantityPerPackage, Quantity.fromInt(8));
  });

  test('crea personas con alias opcional y rechaza duplicados con ValidationFailure', () async {
    final created = await repository.createPerson(
      const CreatePersonParams(name: 'Pedro Hernández', alias: 'Pete'),
    );
    expect(created, isA<Success<Person>>());
    final person = (created as Success<Person>).value;
    expect(person.alias, 'Pete');
    expect(person.displayName, 'Pete');

    final duplicate = await repository.createPerson(
      const CreatePersonParams(name: 'Pedro Hernández'),
    );
    expect(duplicate, isA<FailureResult<Person>>());
    expect((duplicate as FailureResult).failure, isA<ValidationFailure>());
  });
  test(
    'persiste la última categoría seleccionada para nuevos productos',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final firstRepo = CatalogsRepositoryImpl(
        db.catalogsDao,
        preferences: preferences,
      );

      expect(await firstRepo.getLastSelectedProductCategoryId(), isNull);
      await firstRepo.setLastSelectedProductCategoryId(7);

      // Una nueva instancia conserva la preferencia guardada.
      final secondRepo = CatalogsRepositoryImpl(
        db.catalogsDao,
        preferences: preferences,
      );
      expect(await secondRepo.getLastSelectedProductCategoryId(), 7);
    },
  );
}
