import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/utils/day_filter.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/movement.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/reports/domain/entities/movement_log_entry.dart';
import 'package:stoko/features/reports/domain/utils/sales_history_filter.dart';
import 'package:stoko/features/service_points/domain/entities/work_session.dart';

void main() {
  const product = Product(
    id: 1,
    categoryId: 10,
    sku: 'GORR-001',
    name: 'Gorra Negra',
    baseUnit: 'pza',
    allowDecimals: false,
    isActive: true,
  );

  MovementLogEntry makeEntry({
    required int id,
    required MovementType type,
    required DateTime createdAt,
    int? sessionId,
    Money? cost,
    bool isVoided = false,
  }) {
    return MovementLogEntry(
      movement: Movement(
        id: id,
        servicePointId: 1,
        productId: product.id,
        sessionId: sessionId,
        type: type,
        zone: StockZone.sales,
        quantity: Quantity.fromInt(1),
        isPositive: true,
        totalCost: cost,
        isVoided: isVoided,
        createdAt: createdAt,
      ),
      product: product,
      categoryName: 'Gorras',
    );
  }

  test('filtra por día, acota sesiones y suma solo ventas vigentes', () {
    const tz = 'America/Merida';
    final day1 = DateTime.utc(2026, 12, 29, 18, 0); // 29/dic 12:00 Mérida
    final day2 = DateTime.utc(2026, 12, 30, 18, 0); // 30/dic 12:00 Mérida

    final sessions = [
      WorkSession(
        id: 1,
        servicePointId: 1,
        openedAt: DateTime.utc(2026, 12, 29, 15, 0),
        closedAt: DateTime.utc(2026, 12, 29, 23, 0),
      ),
      WorkSession(
        id: 2,
        servicePointId: 1,
        openedAt: DateTime.utc(2026, 12, 30, 15, 0),
      ),
    ];

    final entries = [
      makeEntry(
        id: 1,
        type: MovementType.sale,
        createdAt: day1,
        sessionId: 1,
        cost: Money.parse('250.00'),
      ),
      makeEntry(
        id: 2,
        type: MovementType.sale,
        createdAt: day2,
        sessionId: 2,
        cost: Money.parse('250.00'),
      ),
      makeEntry(
        id: 3,
        type: MovementType.customerReturn,
        createdAt: day2,
        sessionId: 2,
      ),
      makeEntry(
        id: 4,
        type: MovementType.sale,
        createdAt: day2,
        sessionId: 2,
        cost: Money.parse('250.00'),
        isVoided: true,
      ),
      // Compras no deben aparecer en el historial de ventas.
      makeEntry(id: 5, type: MovementType.purchase, createdAt: day2),
    ];

    final resultDay2 = SalesHistoryFilter.evaluate(
      allEntries: entries,
      workSessions: sessions,
      criteria: SalesHistoryFilterCriteria(
        dayFilter: DayFilter.custom(DateTime(2026, 12, 30)),
      ),
      timezoneId: tz,
      now: day2,
    );

    expect(
      resultDay2.filteredEntries.length,
      2,
    ); // 1 venta vigente + 1 devolución
    expect(resultDay2.activeSalesCount, 1);
    expect(resultDay2.returnsCount, 1);
    expect(resultDay2.totalMoney, Money.parse('250.00'));
    // Solo la sesión 2 debe aparecer visible para el 30/dic.
    expect(resultDay2.visibleSessions.map((s) => s.id), [2]);
  });

  test('venta de madrugada en sesión que cruza medianoche pertenece al día de apertura y resta devoluciones del total neto', () {
    const tz = 'America/Merida';
    // Sesión de feria: abre 30/dic 11:00 Mérida (17:00 UTC), cierra 31/dic 03:00 Mérida (09:00 UTC).
    final fairSession = WorkSession(
      id: 7,
      servicePointId: 1,
      openedAt: DateTime.utc(2026, 12, 30, 17, 0),
      closedAt: DateTime.utc(2026, 12, 31, 9, 0),
    );
    // Venta registrada a las 02:15 a.m. del 31/dic Mérida (08:15 UTC).
    final lateNightSale = makeEntry(
      id: 10,
      type: MovementType.sale,
      createdAt: DateTime.utc(2026, 12, 31, 8, 15),
      sessionId: 7,
      cost: Money.parse('500.00'),
    );
    // Devolución en la misma sesión por $150.00.
    final sameSessionReturn = makeEntry(
      id: 11,
      type: MovementType.customerReturn,
      createdAt: DateTime.utc(2026, 12, 31, 8, 30),
      sessionId: 7,
      cost: Money.parse('150.00'),
    );

    final dec30 = SalesHistoryFilter.evaluate(
      allEntries: [lateNightSale, sameSessionReturn],
      workSessions: [fairSession],
      criteria: SalesHistoryFilterCriteria(
        dayFilter: DayFilter.custom(DateTime(2026, 12, 30)),
      ),
      timezoneId: tz,
    );
    expect(dec30.filteredEntries.length, 2);
    expect(dec30.visibleSessions.map((s) => s.id), [7]);
    expect(dec30.totalMoney, Money.parse('350.00'));

    // Al filtrar por 31/dic no debe aparecer porque la sesión abrió el 30/dic.
    final dec31 = SalesHistoryFilter.evaluate(
      allEntries: [lateNightSale, sameSessionReturn],
      workSessions: [fairSession],
      criteria: SalesHistoryFilterCriteria(
        dayFilter: DayFilter.custom(DateTime(2026, 12, 31)),
      ),
      timezoneId: tz,
    );
    expect(dec31.filteredEntries, isEmpty);
    expect(dec31.visibleSessions, isEmpty);
  });

  test(
    'venta de madrugada en sesión que cruza medianoche pertenece al día de apertura y resta devoluciones del total neto',
    () {
      const tz = 'America/Merida';
      // Sesión de feria: abre 30/dic 11:00 Mérida (17:00 UTC), cierra 31/dic 03:00 Mérida (09:00 UTC).
      final fairSession = WorkSession(
        id: 7,
        servicePointId: 1,
        openedAt: DateTime.utc(2026, 12, 30, 17, 0),
        closedAt: DateTime.utc(2026, 12, 31, 9, 0),
      );
      // Venta registrada a las 02:15 a.m. del 31/dic Mérida (08:15 UTC).
      final lateNightSale = makeEntry(
        id: 10,
        type: MovementType.sale,
        createdAt: DateTime.utc(2026, 12, 31, 8, 15),
        sessionId: 7,
        cost: Money.parse('500.00'),
      );
      // Devolución en la misma sesión por $150.00.
      final sameSessionReturn = makeEntry(
        id: 11,
        type: MovementType.customerReturn,
        createdAt: DateTime.utc(2026, 12, 31, 8, 30),
        sessionId: 7,
        cost: Money.parse('150.00'),
      );

      final dec30 = SalesHistoryFilter.evaluate(
        allEntries: [lateNightSale, sameSessionReturn],
        workSessions: [fairSession],
        criteria: SalesHistoryFilterCriteria(
          dayFilter: DayFilter.custom(DateTime(2026, 12, 30)),
        ),
        timezoneId: tz,
      );
      expect(dec30.filteredEntries.length, 2);
      expect(dec30.visibleSessions.map((s) => s.id), [7]);
      expect(dec30.totalMoney, Money.parse('350.00'));

      // Al filtrar por 31/dic no debe aparecer porque la sesión abrió el 30/dic.
      final dec31 = SalesHistoryFilter.evaluate(
        allEntries: [lateNightSale, sameSessionReturn],
        workSessions: [fairSession],
        criteria: SalesHistoryFilterCriteria(
          dayFilter: DayFilter.custom(DateTime(2026, 12, 31)),
        ),
        timezoneId: tz,
      );
      expect(dec31.filteredEntries, isEmpty);
      expect(dec31.visibleSessions, isEmpty);
    },
  );
}
