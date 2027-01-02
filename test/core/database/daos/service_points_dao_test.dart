import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/features/service_points/domain/entities/service_point_status.dart';

void main() {
  late AppDatabase db;
  late ServicePointsDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = db.servicePointsDao;
  });

  tearDown(() async {
    await db.close();
  });

  group('ServicePointsDao', () {
    test('crea, actualiza, filtra por estado y cierra puntos', () async {
      final start = DateTime(2026, 12, 1, 8);
      final first = await dao.insertServicePoint(
        CreateServicePointDaoParams(name: 'Feria Norte', startDate: start),
      );
      final second = await dao.insertServicePoint(
        CreateServicePointDaoParams(
          name: 'Feria Sur',
          startDate: start.add(const Duration(days: 1)),
          originPointId: first.id,
        ),
      );

      await dao.updateServicePoint(
        UpdateServicePointDaoParams(
          id: second.id,
          name: 'Feria Sur Edición 2',
          startDate: start.add(const Duration(days: 1)),
        ),
      );
      await dao.closeServicePoint(
        CloseServicePointDaoParams(
          id: first.id,
          endDate: start.add(const Duration(hours: 10)),
        ),
      );

      final active = await dao.getServicePoints(
        status: ServicePointStatus.active,
      );
      final closed = await dao.getServicePoints(
        status: ServicePointStatus.closed,
      );

      expect(active.map((p) => p.name), ['Feria Sur Edición 2']);
      expect(active.first.originPointId, first.id);
      expect(closed.map((p) => p.id), [first.id]);
      expect(closed.first.endDate, isNotNull);
    });

    test('impone llave foránea en originPointId', () async {
      await expectLater(
        () => dao.insertServicePoint(
          CreateServicePointDaoParams(
            name: 'Inválido',
            startDate: DateTime(2026, 12, 1),
            originPointId: '999',
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });

    test(
      'impone unicidad compuesta (servicePointId, productId) en point_stocks',
      () async {
        final category = await db.catalogsDao.insertCategory(
          const CreateCategoryDaoParams(code: 'AGU-001', name: 'Aguas'),
        );
        final product = await db.catalogsDao.insertProduct(
          CreateProductDaoParams(
            categoryId: category.id,
            name: 'Agua 1L',
            baseUnit: 'pza',
          ),
        );
        final point = await dao.insertServicePoint(
          CreateServicePointDaoParams(
            name: 'Base',
            startDate: DateTime(2026, 12, 1),
          ),
        );

        await db
            .into(db.pointStocks)
            .insert(
              PointStocksCompanion.insert(
                servicePointId: point.id,
                productId: product.id,
              ),
            );

        await expectLater(
          () => db
              .into(db.pointStocks)
              .insert(
                PointStocksCompanion.insert(
                  servicePointId: point.id,
                  productId: product.id,
                ),
              ),
          throwsA(isA<Exception>()),
        );
      },
    );
  });
}
