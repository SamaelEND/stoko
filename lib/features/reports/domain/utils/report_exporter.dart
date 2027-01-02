import 'package:csv/csv.dart';

import '../../../../core/utils/formatters.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../../inventory/domain/entities/stock_zone.dart';
import '../entities/movement_log_entry.dart';
import '../entities/person_consumption_summary.dart';
import '../entities/reconciliation_row.dart';
import '../entities/reconciliation_snapshot.dart';

/// Utilidades puras para generar resumen de WhatsApp y archivos CSV.
abstract final class ReportExporter {
  /// Genera texto formateado listo para pegar en WhatsApp a partir del Cuadrante de Cuadre.
  static String buildWhatsAppSummary(ReconciliationReport report) {
    final buffer = StringBuffer()
      ..writeln('*Resumen de Inventario — ${report.servicePointName}*')
      ..writeln();

    if (report.rows.isEmpty) {
      buffer.writeln('Sin movimientos registrados.');
      return buffer.toString().trimRight();
    }

    for (final row in report.rows) {
      final allow = row.product.allowDecimals;
      final unit = row.product.baseUnit;
      String fmt(dynamic q) => q.format(allowDecimals: allow) as String;
      final statusIcon = row.isBalanced ? 'OK' : 'DIF';

      buffer.writeln(
        '*${row.product.name}* (${row.categoryName}) [$statusIcon]',
      );
      buffer.writeln(
        '  Ini: ${fmt(row.initialStock)} · Comp: ${fmt(row.purchases)} · Aj: ${fmt(row.netAdjustments)} · Vta: ${fmt(row.sales)} · Uso: ${fmt(row.internalUse)} · Merma: ${fmt(row.waste)}',
      );
      buffer.writeln(
        '  Final: ${fmt(row.actualFinal)} $unit (Bodega: ${fmt(row.actualWarehouse)} / Venta: ${fmt(row.actualSales)})',
      );
    }

    if (!report.totalPurchaseCost.isZero) {
      buffer
        ..writeln()
        ..writeln(
          '*Total gastado en compras:* ${report.totalPurchaseCost.format()}',
        );
    }
    return buffer.toString().trimRight();
  }

  /// Exporta el Cuadrante de Cuadre a formato CSV estándar.
  static String buildReconciliationCsv(ReconciliationReport report) {
    final table = <List<Object?>>[
      [
        'Producto',
        'Categoría',
        'Unidad',
        'Inicial',
        'Compras',
        'Ajustes',
        'Ventas',
        'Uso Interno',
        'Mermas',
        'Bodega Final',
        'Venta Final',
        'Saldo Final',
        'Cuadre',
        'Costo Compras',
      ],
      for (final row in report.rows)
        [
          row.product.name,
          row.categoryName,
          row.product.baseUnit,
          row.initialStock.format(allowDecimals: row.product.allowDecimals),
          row.purchases.format(allowDecimals: row.product.allowDecimals),
          row.netAdjustments.format(allowDecimals: row.product.allowDecimals),
          row.sales.format(allowDecimals: row.product.allowDecimals),
          row.internalUse.format(allowDecimals: row.product.allowDecimals),
          row.waste.format(allowDecimals: row.product.allowDecimals),
          row.actualWarehouse.format(allowDecimals: row.product.allowDecimals),
          row.actualSales.format(allowDecimals: row.product.allowDecimals),
          row.actualFinal.format(allowDecimals: row.product.allowDecimals),
          row.isBalanced ? 'OK' : 'DIFERENCIA',
          row.purchaseCost.isZero ? '' : row.purchaseCost.toString(),
        ],
    ];
    return csv.encode(table);
  }

  /// Exporta el Historial de ventas y devoluciones a formato CSV plano.
  static String buildSalesHistoryCsv(
    List<MovementLogEntry> entries, {
    Map<String, String> sessionLabelsById = const {},
    String? timezoneId,
  }) {
    final table = <List<Object?>>[
      [
        'Fecha',
        'Sesión',
        'Tipo',
        'SKU',
        'Producto',
        'Categoría',
        'Cantidad',
        'Unidad',
        'Cliente',
        'Monto',
        'Nota',
      ],
      for (final entry in entries)
        () {
          final m = entry.movement;
          final isReturn = m.type == MovementType.customerReturn;
          final amount = m.totalCost == null
              ? ''
              : (isReturn
                    ? '-${m.totalCost!.value.toStringAsFixed(2)}'
                    : m.totalCost!.value.toStringAsFixed(2));
          return [
            Formatters.formatDateTime(m.createdAt, timezoneId: timezoneId),
            m.sessionId == null
                ? 'Sin sesión'
                : (sessionLabelsById[m.sessionId!] ?? 'Sesión #${m.sessionId}'),
            movementTypeLabel(m.type),
            entry.product.sku,
            entry.productDisplayName,
            entry.categoryName,
            m.quantity.format(allowDecimals: entry.product.allowDecimals),
            entry.product.baseUnit,
            entry.person?.displayName ?? 'Cliente general',
            amount,
            m.note ?? '',
          ];
        }(),
    ];
    return csv.encode(table);
  }

  /// Exporta la Bitácora filtrada a formato CSV estándar.
  static String buildMovementLogCsv(
    List<MovementLogEntry> entries, {
    Map<String, String> sessionLabelsById = const {},
    String? timezoneId,
  }) {
    final includeSession = sessionLabelsById.isNotEmpty;
    final table = <List<Object?>>[
      [
        'Fecha',
        if (includeSession) 'Sesión',
        'Producto',
        'Categoría',
        'Tipo',
        'Zona',
        'Cantidad',
        'Unidad',
        'Persona',
        'Monto / Costo',
        'Nota',
      ],
      for (final entry in entries)
        [
          Formatters.formatDateTime(
            entry.movement.createdAt,
            timezoneId: timezoneId,
          ),
          if (includeSession)
            entry.movement.sessionId == null
                ? 'Sin sesión'
                : (sessionLabelsById[entry.movement.sessionId!] ??
                      'Sesión #${entry.movement.sessionId}'),
          entry.productDisplayName,
          entry.categoryName,
          movementTypeLabel(entry.movement.type),
          entry.movement.zone == StockZone.warehouse ? 'Bodega' : 'Venta',
          entry.movement.quantity.format(
            allowDecimals: entry.product.allowDecimals,
          ),
          entry.product.baseUnit,
          entry.person?.displayName ?? '',
          entry.movement.totalCost?.toString() ?? '',
          entry.movement.note ?? '',
        ],
    ];
    return csv.encode(table);
  }

  /// Genera resumen de Bitácora formateado para WhatsApp.
  static String buildMovementLogWhatsAppSummary({
    required String servicePointName,
    required List<MovementLogEntry> entries,
    Map<String, String> sessionLabelsById = const {},
    String? timezoneId,
  }) {
    final buffer = StringBuffer()
      ..writeln('*Bitácora de Movimientos — $servicePointName*')
      ..writeln('Movimientos: ${entries.length}')
      ..writeln();

    if (entries.isEmpty) {
      buffer.writeln('Sin movimientos para exportar.');
      return buffer.toString().trimRight();
    }

    for (final entry in entries) {
      final m = entry.movement;
      final qty = m.quantity.format(allowDecimals: entry.product.allowDecimals);
      final sessionText = sessionLabelsById.isEmpty
          ? ''
          : ' · ${m.sessionId == null ? 'Sin sesión' : (sessionLabelsById[m.sessionId!] ?? 'Sesión #${m.sessionId}')}';
      final costText = m.totalCost != null ? ' · ${m.totalCost!.format()}' : '';
      buffer.writeln(
        '• ${Formatters.formatDateTime(m.createdAt, timezoneId: timezoneId)} · ${movementTypeLabel(m.type)} · *${entry.productDisplayName}* ($qty ${entry.product.baseUnit})$costText$sessionText',
      );
    }
    return buffer.toString().trimRight();
  }

  /// Exporta los cortes guardados a CSV estándar (incluyendo tipo y alcance).
  static String buildSnapshotsCsv(
    List<ReconciliationSnapshot> snapshots, {
    String? timezoneId,
  }) {
    final table = <List<Object?>>[
      [
        'Fecha',
        'Tipo',
        'Producto / Categoría',
        'Alcance',
        'Unidad',
        'Bodega sistema',
        'Venta sistema',
        'Esperado',
        'Conteo manual',
        'Diferencia',
        'Nota',
      ],
      for (final s in snapshots)
        [
          Formatters.formatDateTime(s.createdAt, timezoneId: timezoneId),
          s.isProductCut ? 'Producto' : 'Categoría',
          s.scopeLabel,
          s.countTarget.label,
          s.baseUnit,
          s.expectedWarehouse.format(allowDecimals: s.allowDecimals),
          s.expectedSales.format(allowDecimals: s.allowDecimals),
          s.expectedForTarget.format(allowDecimals: s.allowDecimals),
          s.manualCount.format(allowDecimals: s.allowDecimals),
          s.difference.format(allowDecimals: s.allowDecimals),
          s.note ?? '',
        ],
    ];
    return csv.encode(table);
  }

  /// Exporta el consumo por personal a CSV estándar.
  static String buildPersonConsumptionCsv(
    List<PersonConsumptionSummary> summaries,
  ) {
    final table = <List<Object?>>[
      ['Personal', 'SKU', 'Producto', 'Cantidad', 'Unidad'],
      for (final summary in summaries)
        for (final item in summary.items)
          [
            summary.person.displayName,
            item.product.sku,
            item.product.name,
            item.quantity.format(allowDecimals: item.product.allowDecimals),
            item.product.baseUnit,
          ],
    ];
    return csv.encode(table);
  }

  static String movementTypeLabel(MovementType type) => switch (type) {
    MovementType.initialInventory => 'Inventario inicial',
    MovementType.purchase => 'Compra',
    MovementType.transferToSales => 'Traspaso a Venta',
    MovementType.returnToWarehouse => 'Devolución a Bodega',
    MovementType.sale => 'Venta',
    MovementType.customerReturn => 'Devolución de cliente',
    MovementType.internalUse => 'Uso interno',
    MovementType.waste => 'Merma',
    MovementType.adjustment => 'Ajuste',
  };
}
