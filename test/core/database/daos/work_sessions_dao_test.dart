import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/database/daos/work_sessions_dao.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';

void main() {
  late AppDatabase db;
  late int pointId;
  late int productId;
  late int personId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final cat = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'BEB-001', name: 'Bebidas'),
    );
    final prod = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: cat.id,
        sku: 'BEB-001',
        name: 'Agua 1L',
        baseUnit: 'pza',
      ),
    );
    final person = await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Ana'),
    );
    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Sucursal Norte',
        startDate: DateTime.utc(2026, 12, 30, 12),
      ),
    );
    pointId = point.id;
    productId = prod.id;
    personId = person.id;
  });

  tearDown(() => db.close());

  test(
    'abre y cierra sesiones impidiendo dos sesiones abiertas simultáneas',
    () async {
      final opened = await db.workSessionsDao.openWorkSession(
        OpenWorkSessionDaoParams(
          servicePointId: pointId,
          description: '  Turno tarde  ',
          openedAt: DateTime.utc(2026, 12, 30, 17),
        ),
      );
      expect(opened.description, 'Turno tarde');
      expect(opened.closedAt, isNull);

      await expectLater(
        db.workSessionsDao.openWorkSession(
          OpenWorkSessionDaoParams(
            servicePointId: pointId,
            openedAt: DateTime.utc(2026, 12, 30, 18),
          ),
        ),
        throwsStateError,
      );

      final closed = await db.workSessionsDao.closeWorkSession(
        CloseWorkSessionDaoParams(
          sessionId: opened.id,
          closedAt: DateTime.utc(2026, 12, 31, 3, 15),
        ),
      );
      expect(closed.closedAt, isNotNull);
      expect(await db.workSessionsDao.getOpenWorkSession(pointId), isNull);

      await expectLater(
        db.workSessionsDao.closeWorkSession(
          CloseWorkSessionDaoParams(
            sessionId: opened.id,
            closedAt: DateTime.utc(2026, 12, 31, 4),
          ),
        ),
        throwsStateError,
      );
    },
  );

  test('asigna sessionId automáticamente a movimientos con sesión abierta y null sin sesión', () async {
    // Sin sesión abierta -> sessionId = null
    final withoutSession = await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.purchase,
        zone: StockZone.sales,
        quantityThousandths: 10000,
        createdAt: DateTime.utc(2026, 12, 30, 15),
      ),
    );
    expect(withoutSession.sessionId, isNull);

    // Con sesión abierta -> todos los movimientos heredan sessionId
    final session = await db.workSessionsDao.openWorkSession(
      OpenWorkSessionDaoParams(
        servicePointId: pointId,
        description: 'Turno noche',
        openedAt: DateTime.utc(2026, 12, 30, 17),
      ),
    );
    final sale = await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.sale,
        zone: StockZone.sales,
        quantityThousandths: 4000,
        createdAt: DateTime.utc(2026, 12, 30, 22),
      ),
    );
    final internalUse = await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        personId: personId,
        type: MovementType.internalUse,
        zone: StockZone.sales,
        quantityThousandths: 1000,
        createdAt: DateTime.utc(2026, 12, 31, 1, 30),
      ),
    );
    expect(sale.sessionId, session.id);
    expect(internalUse.sessionId, session.id);

    // Cerramos la sesión y registramos otra venta -> sessionId = null
    await db.workSessionsDao.closeWorkSession(
      CloseWorkSessionDaoParams(
        sessionId: session.id,
        closedAt: DateTime.utc(2026, 12, 31, 3),
      ),
    );
    final afterClose = await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        personId: personId,
        type: MovementType.internalUse,
        zone: StockZone.sales,
        quantityThousandths: 2000,
        createdAt: DateTime.utc(2026, 12, 31, 4),
      ),
    );
    expect(afterClose.sessionId, isNull);

    // Anulación parcial de la venta conserva el sessionId original
    final partialVoid = await db.movementsDao.voidMovement(
      sale.id,
      reason: 'Error de captura',
      quantityThousandths: 1000,
      voidedAt: DateTime.utc(2026, 12, 31, 5),
    );
    expect(partialVoid.isVoided, isTrue);
    expect(partialVoid.sessionId, session.id);

    // Filtro de consumo por personal por sesión vs sin sesión
    final inSessionConsumption = await db.reportsDao.getConsumptionByPerson(
      servicePointId: pointId,
      sessionId: session.id,
    );
    expect(inSessionConsumption, hasLength(1));
    expect(inSessionConsumption.first.totalQuantityThousandths, 1000);

    final withoutSessionConsumption = await db.reportsDao
        .getConsumptionByPerson(
          servicePointId: pointId,
          onlyWithoutSession: true,
        );
    expect(withoutSessionConsumption, hasLength(1));
    expect(withoutSessionConsumption.first.totalQuantityThousandths, 2000);
  });

  test(
    'cerrar un punto de servicio cierra automáticamente su sesión abierta',
    () async {
      final session = await db.workSessionsDao.openWorkSession(
        OpenWorkSessionDaoParams(
          servicePointId: pointId,
          description: 'Jornada única',
          openedAt: DateTime.utc(2026, 12, 30, 17),
        ),
      );
      expect(session.closedAt, isNull);

      final closeTime = DateTime.utc(2026, 12, 31, 2);
      await db.servicePointsDao.closeServicePoint(
        CloseServicePointDaoParams(id: pointId, endDate: closeTime),
      );

      expect(await db.workSessionsDao.getOpenWorkSession(pointId), isNull);
      final sessions = await db.workSessionsDao.getWorkSessions(pointId);
      expect(sessions, hasLength(1));
      expect(sessions.first.closedAt, isNotNull);
    },
  );
}
