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
    test('crea, actualiza, ordena y filtra categorías', () async {
      final drinks = await dao.insertCategory(
        const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
      );
      final waters = await dao.insertCategory(
        const CreateCategoryDaoParams(code: 'AGU-001', name: 'Aguas'),
      );

      await dao.updateCategory(
        UpdateCategoryDaoParams(
          id: drinks.id,
          code: 'REF-001',
          name: 'Refrescos Fríos',
          isActive: false,
        ),
      );

      final all = await dao.getCategories();
      final activeOnly = await dao.getCategories(onlyActive: true);

      expect(all.map((c) => c.name), ['Aguas', 'Refrescos Fríos']);
      expect(activeOnly.map((c) => c.id), [waters.id]);
      expect((await dao.getCategoryById(drinks.id))?.isActive, isFalse);
    });

    test('impone unicidad en nombre de categorías y personas', () async {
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

      await dao.insertPerson(const CreatePersonDaoParams(name: 'Pedro'));
      await expectLater(
        () => dao.insertPerson(const CreatePersonDaoParams(name: 'Pedro')),
        throwsA(isA<Exception>()),
      );
    });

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
          packageName: 'Caja',
          quantityPerPackageThousandths: 24000,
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
          packageName: 'Reja',
          quantityPerPackageThousandths: 24000,
          isActive: false,
        ),
      );

      expect((await dao.getProducts(categoryId: catA.id)).length, 1);
      expect((await dao.getProducts(onlyActive: true)).length, 1);
      final updated = await dao.getProductById(soda.id);
      expect(updated?.packageName, 'Reja');
      expect(updated?.isActive, isFalse);
    });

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
