import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';

void main() {
  late AppDatabase db;
  late CatalogsDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = db.catalogsDao;
  });

  tearDown(() async {
    await db.close();
  });

  group('CatalogsDao', () {
    test(
      'crea, actualiza, ordena y filtra categorías con descripción',
      () async {
        final drinks = await dao.insertCategory(
          const CreateCategoryDaoParams(
            code: 'REF-001',
            name: 'Refrescos',
            description: 'Bebidas frías',
          ),
        );
        final waters = await dao.insertCategory(
          const CreateCategoryDaoParams(code: 'AGU-001', name: 'Aguas'),
        );

        await dao.updateCategory(
          UpdateCategoryDaoParams(
            id: drinks.id,
            code: 'REF-001',
            name: 'Refrescos Fríos',
            description: 'Bebidas frías y refrescos',
            isActive: false,
          ),
        );

        final all = await dao.getCategories();
        final activeOnly = await dao.getCategories(onlyActive: true);

        expect(
          all.map((c) => c.name),
          containsAll(['Aguas', 'Refrescos Fríos', 'Abarrotes', 'Bebidas']),
        );
        expect(activeOnly.map((c) => c.id), contains(waters.id));
        expect(activeOnly.map((c) => c.id), isNot(contains(drinks.id)));
        final reloaded = await dao.getCategoryById(drinks.id);
        expect(reloaded?.isActive, isFalse);
        expect(reloaded?.description, 'Bebidas frías y refrescos');
      },
    );

    test(
      'impone unicidad en nombre de categorías, presentaciones y personas',
      () async {
        await dao.insertCategory(
          const CreateCategoryDaoParams(code: 'PAN-001', name: 'Pan'),
        );
        await expectLater(
          () => dao.insertCategory(
            const CreateCategoryDaoParams(code: 'PAN-002', name: 'Pan'),
          ),
          throwsA(isA<Exception>()),
        );
        await expectLater(
          () => dao.insertCategory(
            const CreateCategoryDaoParams(code: 'PAN-001', name: 'Panadería'),
          ),
          throwsA(isA<Exception>()),
        );

        await dao.insertPackage(
          const CreatePackageDaoParams(
            name: 'Six',
            description: 'Contenedor con seis unidades',
          ),
        );
        await expectLater(
          () => dao.insertPackage(const CreatePackageDaoParams(name: 'Six')),
          throwsA(isA<Exception>()),
        );
        // Las semillas base ya existen al abrir una base nueva.
        await expectLater(
          () => dao.insertPackage(const CreatePackageDaoParams(name: 'Caja')),
          throwsA(isA<Exception>()),
        );

        await dao.insertPerson(const CreatePersonDaoParams(name: 'Pedro'));
        await expectLater(
          () => dao.insertPerson(const CreatePersonDaoParams(name: 'Pedro')),
          throwsA(isA<Exception>()),
        );
      },
    );

    test('impone llave foránea en productos', () async {
      await expectLater(
        () => dao.insertProduct(
          const CreateProductDaoParams(
            categoryId: 999,
            name: 'Coca-Cola',
            baseUnit: 'pza',
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('crea, actualiza y filtra productos por categoría y estado', () async {
      final catA = await dao.insertCategory(
        const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
      );
      final catB = await dao.insertCategory(
        const CreateCategoryDaoParams(code: 'TOR-001', name: 'Tortillas'),
      );

      final soda = await dao.insertProduct(
        CreateProductDaoParams(
          categoryId: catA.id,
          name: 'Coca-Cola',
          baseUnit: 'pza',
        ),
      );
      await dao.insertProduct(
        CreateProductDaoParams(
          categoryId: catB.id,
          name: 'Tortilla Maíz',
          baseUnit: 'kg',
          allowDecimals: true,
        ),
      );

      await dao.updateProduct(
        UpdateProductDaoParams(
          id: soda.id,
          categoryId: catA.id,
          sku: soda.sku,
          name: 'Coca-Cola 600ml',
          baseUnit: 'pza',
          allowDecimals: false,
          isActive: false,
        ),
      );

      expect((await dao.getProducts(categoryId: catA.id)).length, 1);
      expect((await dao.getProducts(onlyActive: true)).length, 1);
      final updated = await dao.getProductById(soda.id);
      expect(updated?.name, 'Coca-Cola 600ml');
      expect(updated?.isActive, isFalse);
    });

    test(
      'actualiza precio de venta y presentaciones compartidas entre productos',
      () async {
        final category = await dao.insertCategory(
          const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
        );
        final soda = await dao.insertProduct(
          CreateProductDaoParams(
            categoryId: category.id,
            name: 'Coca-Cola 600ml',
            baseUnit: 'pza',
          ),
        );
        final water = await dao.insertProduct(
          CreateProductDaoParams(
            categoryId: category.id,
            name: 'Agua 600ml',
            baseUnit: 'pza',
          ),
        );
        final caja = (await dao.getPackages()).firstWhere(
          (p) => p.name == 'Caja',
        );

        await dao.updateProductSalePrice(
          UpdateProductSalePriceDaoParams(id: soda.id, salePriceCents: 15050),
        );
        expect((await dao.getProductById(soda.id))?.salePriceCents, 15050);

        // Editar identidad del producto no altera el precio ya capturado.
        await dao.updateProduct(
          UpdateProductDaoParams(
            id: soda.id,
            categoryId: category.id,
            sku: soda.sku,
            name: 'Coca-Cola 600ml Fría',
            baseUnit: 'pza',
            allowDecimals: false,
            isActive: true,
          ),
        );
        expect((await dao.getProductById(soda.id))?.salePriceCents, 15050);

        await dao.updateProductPackages(
          UpdateProductPackagesDaoParams(
            productId: soda.id,
            packages: [
              ProductPackageDaoItem(
                packageId: caja.id,
                quantityPerPackageThousandths: 24000,
              ),
            ],
          ),
        );
        await dao.updateProductPackages(
          UpdateProductPackagesDaoParams(
            productId: water.id,
            packages: [
              ProductPackageDaoItem(
                packageId: caja.id,
                quantityPerPackageThousandths: 12000,
              ),
            ],
          ),
        );
        expect(await dao.getAllProductPackages(), hasLength(2));
        expect(
          (await dao.getPackages()).any(
            (p) => p.id == caja.id && p.name == 'Caja',
          ),
          isTrue,
        );

        await dao.updateProductSalePrice(
          UpdateProductSalePriceDaoParams(id: soda.id),
        );
        expect((await dao.getProductById(soda.id))?.salePriceCents, isNull);
      },
    );

    test('crea, actualiza y filtra personas', () async {
      final ana = await dao.insertPerson(
        const CreatePersonDaoParams(name: 'Ana'),
      );
      await dao.insertPerson(const CreatePersonDaoParams(name: 'Luis'));

      await dao.updatePerson(
        UpdatePersonDaoParams(id: ana.id, name: 'Ana María', isActive: false),
      );

      final all = await dao.getPeople();
      final active = await dao.getPeople(onlyActive: true);

      expect(all.map((p) => p.name), ['Ana María', 'Luis']);
      expect(active.map((p) => p.name), ['Luis']);
    });
  });
}
