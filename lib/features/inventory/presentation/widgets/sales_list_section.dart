import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../reports/domain/entities/movement_log_entry.dart';
import '../../../service_points/domain/entities/service_point.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement_type.dart';
import 'sale_row_card.dart';

/// Vista de respaldo en Ventas cuando aún no existe un punto de servicio activo.
class SalesNoActivePointScaffold extends StatelessWidget {
  const SalesNoActivePointScaffold({
    super.key,
    required this.onGoToServicePoints,
  });

  final VoidCallback onGoToServicePoints;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          AppPageHeader(
            sectionLabel: 'Operación',
            title: 'Ventas',
            onManageServicePoints: onGoToServicePoints,
          ),
          Expanded(
            child: ContentBounds(
              child: GenericEmptyState(
                icon: Icons.point_of_sale_outlined,
                title: 'Selecciona o crea un punto de servicio',
                subtitle: 'Necesitas un punto de servicio activo para registrar y consultar ventas.',
                actionLabel: 'Ir a puntos de servicio',
                onAction: onGoToServicePoints,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cuerpo desplazable de la vista de Ventas con estados vacíos y listado de tarjetas.
class SalesListSection extends StatelessWidget {
  const SalesListSection({
    super.key,
    required this.toolbar,
    required this.activePoint,
    required this.invItems,
    required this.scopeSales,
    required this.filtered,
    required this.hasOpenSession,
    required this.showSalesList,
    required this.onShowSales,
    required this.onGoToCatalog,
    required this.onClearFilters,
    required this.onVoidSale,
    this.onOpenSession,
    this.onNewSale,
    this.onOpenSalesHistory,
  });

  final Widget toolbar;
  final ServicePoint activePoint;
  final List<InventoryItem> invItems;
  final List<MovementLogEntry> scopeSales;
  final List<MovementLogEntry> filtered;
  final bool hasOpenSession;
  final bool showSalesList;
  final VoidCallback onShowSales;
  final VoidCallback onGoToCatalog;
  final VoidCallback onClearFilters;
  final ValueChanged<MovementLogEntry> onVoidSale;
  final VoidCallback? onOpenSession;
  final VoidCallback? onNewSale;
  final VoidCallback? onOpenSalesHistory;

  @override
  Widget build(BuildContext context) {
    // Sin catálogo/productos no se muestra "Iniciar sesión": dirige directo al catálogo.
    if (invItems.isEmpty) {
      return ListView(
        children: [
          GenericEmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Aún no hay productos en catálogo',
            subtitle: 'Agrega tus productos en Inventario › Catálogo para poder registrar ventas.',
            actionLabel: 'Ir al catálogo',
            onAction: onGoToCatalog,
          ),
        ],
      );
    }

    // Sin sesión activa: ofrece iniciar sesión y acceso rápido al historial en Reportes.
    if (!hasOpenSession) {
      return ListView(
        children: [
          toolbar,
          const SizedBox(height: AppInsets.md),
          GenericEmptyState(
            icon: Icons.schedule_outlined,
            title: 'Sin sesión activa',
            subtitle: 'Inicia una sesión de trabajo para operar el turno actual, o consulta fechas y sesiones anteriores en Reportes › Ventas.',
            actionLabel: onOpenSession != null ? 'Iniciar sesión' : null,
            onAction: onOpenSession,
          ),
          if (onOpenSalesHistory != null) ...[
            const SizedBox(height: AppInsets.sm),
            Center(
              child: OutlinedButton.icon(
                onPressed: onOpenSalesHistory,
                icon: const Icon(Icons.history_rounded, size: 18),
                label: const Text('Ver historial de ventas'),
              ),
            ),
          ],
        ],
      );
    }

    if (!showSalesList) {
      final activeSalesCount = scopeSales
          .where((e) => !e.movement.isVoided)
          .length;
      return SalesListHiddenPlaceholder(
        servicePointName: activePoint.name,
        activeSalesCount: activeSalesCount,
        onShowSales: onShowSales,
      );
    }

    Widget? emptyState;
    if (scopeSales.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.point_of_sale_outlined,
        title: 'Aún no hay ventas en esta sesión',
        subtitle: 'Presiona "Nueva venta" para buscar un producto y registrar la primera venta.',
        actionLabel: onNewSale != null ? 'Nueva venta' : null,
        onAction: onNewSale,
      );
    } else if (filtered.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin ventas coincidentes',
        subtitle: 'Prueba con otro término o limpia los filtros activos.',
        actionLabel: 'Limpiar filtros',
        onAction: onClearFilters,
      );
    }

    if (emptyState != null) {
      return ListView(
        children: [
          toolbar,
          const SizedBox(height: AppInsets.md),
          emptyState,
        ],
      );
    }

    return ListView.separated(
      itemCount: filtered.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppInsets.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppInsets.xs),
            child: toolbar,
          );
        }
        final entry = filtered[index - 1];
        return SaleRowCard(
          entry: entry,
          canVoid:
              activePoint.isActive &&
              entry.movement.type == MovementType.sale &&
              !entry.movement.isVoided,
          onVoid: () => onVoidSale(entry),
        );
      },
    );
  }
}
