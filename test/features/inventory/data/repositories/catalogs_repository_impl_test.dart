import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/inventory/domain/entities/package.dart';
import 'package:stoko/features/people/domain/entities/person.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';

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
      const CreateCategoryParams(
        name: 'Refrescos',
        description: 'Bebidas frías',
      ),
    );
    expect(createdResult, isA<Success<Category>>());
    final created = (createdResult as Success<Category>).value;
    expect(created.name, 'Refrescos');
    expect(created.code, 'REF-002');
    expect(created.description, 'Bebidas frías');
    expect(created.isActive, isTrue);

    final secondAuto = await repository.createCategory(
      const CreateCategoryParams(name: 'Refrescos Light'),
    );
    expect((secondAuto as Success<Category>).value.code, 'REF-003');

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

    // Si choca el prefijo de 3 letras (REF-002), hace fallback automático a 4 letras (REFR-002).
    final fallbackFour = await repository.createCategory(
      const CreateCategoryParams(name: 'Refrescos Sin Azúcar', code: 'REF-002'),
    );
    expect((fallbackFour as Success<Category>).value.code, 'REFR-002');

    // Si el usuario ingresa solo letras en el código, se anexa el siguiente número incremental.
    final lettersOnly = await repository.createCategory(
      const CreateCategoryParams(name: 'Galletas', code: 'bot'),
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
        code: 'BEB-900',
        name: 'Bebidas Propias',
        description: 'Bebidas frías y calientes',
        isActive: false,
      ),
    );
    expect(updatedResult, isA<Success<Category>>());
    final updated = (updatedResult as Success<Category>).value;
    expect(updated.code, 'BEB-900');
    expect(updated.name, 'Bebidas Propias');
    expect(updated.description, 'Bebidas frías y calientes');
    expect(updated.isActive, isFalse);
  });

  test(
    'crea, valida unicidad y actualiza presentaciones del catálogo global',
    () async {
      final costalResult = await repository.createPackage(
        const CreatePackageParams(
          name: 'Costal',
          description: 'Contenedor con varias unidades',
        ),
      );
      expect(costalResult, isA<Success<Package>>());
      final costal = (costalResult as Success<Package>).value;
      expect(costal.name, 'Costal');
      expect(costal.description, 'Contenedor con varias unidades');

      final duplicated = await repository.createPackage(
        const CreatePackageParams(name: 'costal'),
      );
      expect(duplicated, isA<FailureResult<Package>>());
      expect(
        (duplicated as FailureResult).failure,
        const ValidationFailure('Ya existe una presentación con ese nombre.'),
      );
      final seededDuplicate = await repository.createPackage(
        const CreatePackageParams(name: 'caja'),
      );
      expect(seededDuplicate, isA<FailureResult<Package>>());

      final six = await repository.createPackage(
        const CreatePackageParams(name: 'Six', description: '6 unidades'),
      );
      expect(six, isA<Success<Package>>());

      final updated = await repository.updatePackage(
        UpdatePackageParams(
          id: costal.id,
          name: 'Costal Grande',
          description: 'Contenedor grande',
          isActive: false,
        ),
      );
      final updatedPackage = (updated as Success<Package>).value;
      expect(updatedPackage.name, 'Costal Grande');
      expect(updatedPackage.description, 'Contenedor grande');
      expect(updatedPackage.isActive, isFalse);

      final all = await repository.getPackages();
      final names = (all as Success<List<Package>>).value
          .map((p) => p.name)
          .toSet();
      expect(names, containsAll({'Costal Grande', 'Six', 'Caja'}));
      final active = await repository.getPackages(onlyActive: true);
      final activeNames = (active as Success<List<Package>>).value
          .map((p) => p.name)
          .toSet();
      expect(activeNames, isNot(contains('Costal Grande')));
    },
  );

  test('persiste precio de venta y presentaciones compartidas con precisión exacta', () async {
    final category = (await repository.createCategory(
      const CreateCategoryParams(name: 'Refrescos'),
    ) as Success<Category>).value;
    final seededPackages =
        (await repository.getPackages() as Success<List<Package>>).value;
    final caja = seededPackages.firstWhere((p) => p.name == 'Caja');
    final reja = (await repository.createPackage(
      const CreatePackageParams(name: 'Reja'),
    ) as Success<Package>).value;

    final created = (await repository.createProduct(
      CreateProductParams(
        categoryId: category.id,
        name: 'Coca-Cola 600ml',
        baseUnit: 'pza',
      ),
    ) as Success<Product>).value;
    expect(created.packages, isEmpty);
    expect(created.salePrice, isNull);

    final withPrice = (await repository.updateProductSalePrice(
      UpdateProductSalePriceParams(
        id: created.id,
        salePrice: Money.parse('15.50'),
      ),
    ) as Success<Product>).value;
    expect(withPrice.salePrice, Money.parse('15.50'));

    final withPackages = (await repository.updateProductPackages(
      UpdateProductPackagesParams(
        productId: created.id,
        allowDecimals: false,
        packages: [
          ProductPackage(
            packageId: caja.id,
            name: 'Caja',
            quantityPerPackage: Quantity.fromInt(24),
          ),
          ProductPackage(
            packageId: reja.id,
            name: 'Reja',
            quantityPerPackage: Quantity.fromInt(8),
          ),
        ],
      ),
    ) as Success<Product>).value;
    expect(withPackages.packages, hasLength(2));
    expect(withPackages.packages.first.name, 'Caja');
    expect(
      withPackages.packages.first.quantityPerPackage,
      Quantity.fromInt(24),
    );
    expect(withPackages.salePrice, Money.parse('15.50'));

    // Editar la identidad conserva precio y presentaciones.
    final identityUpdated = (await repository.updateProduct(
      UpdateProductParams(
        id: created.id,
        categoryId: category.id,
        sku: created.sku,
        name: 'Coca-Cola 600ml Fría',
        baseUnit: 'pza',
        allowDecimals: false,
        isActive: true,
      ),
    ) as Success<Product>).value;
    expect(identityUpdated.salePrice, Money.parse('15.50'));
    expect(identityUpdated.packages, hasLength(2));

    // Otro producto reutiliza la misma presentación con distinta equivalencia.
    final water = (await repository.createProduct(
      CreateProductParams(
        categoryId: category.id,
        name: 'Agua 600ml',
        baseUnit: 'pza',
      ),
    ) as Success<Product>).value;
    final waterWithPackages = (await repository.updateProductPackages(
      UpdateProductPackagesParams(
        productId: water.id,
        allowDecimals: false,
        packages: [
          ProductPackage(
            packageId: caja.id,
            name: 'Caja',
            quantityPerPackage: Quantity.fromInt(12),
          ),
        ],
      ),
    ) as Success<Product>).value;
    expect(
      waterWithPackages.packages.single.quantityPerPackage,
      Quantity.fromInt(12),
    );

    final fetched = await repository.getProducts();
    final products = (fetched as Success<List<Product>>).value;
    final soda = products.firstWhere((p) => p.id == created.id);
    final mineral = products.firstWhere((p) => p.id == water.id);
    expect(soda.packages.first.packageId, caja.id);
    expect(mineral.packages.first.packageId, caja.id);
    expect(mineral.packages.first.quantityPerPackage, Quantity.fromInt(12));

    final cleared = (await repository.updateProductSalePrice(
      UpdateProductSalePriceParams(id: created.id),
    ) as Success<Product>).value;
    expect(cleared.salePrice, isNull);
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
      await firstRepo.setLastSelectedProductCategoryId('7');

      // Una nueva instancia conserva la preferencia guardada.
      final secondRepo = CatalogsRepositoryImpl(
        db.catalogsDao,
        preferences: preferences,
      );
      expect(await secondRepo.getLastSelectedProductCategoryId(), '7');
    },
  );

  test('limpia y retorna null si SharedPreferences contiene un int legado previo a UUIDv7', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'stoko_last_selected_product_category_id': 42,
    });
    final preferences = await SharedPreferences.getInstance();
    final repo = CatalogsRepositoryImpl(
      db.catalogsDao,
      preferences: preferences,
    );

    expect(await repo.getLastSelectedProductCategoryId(), isNull);
    expect(
      preferences.containsKey('stoko_last_selected_product_category_id'),
      isFalse,
    );
  });

  test(
    'limpia y retorna null si SharedPreferences contiene un int legado previo a UUIDv7',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'stoko_last_selected_product_category_id': 42,
      });
      final preferences = await SharedPreferences.getInstance();
      final repo = CatalogsRepositoryImpl(
        db.catalogsDao,
        preferences: preferences,
      );

      expect(await repo.getLastSelectedProductCategoryId(), isNull);
      expect(
        preferences.containsKey('stoko_last_selected_product_category_id'),
        isFalse,
      );
    },
  );
}
