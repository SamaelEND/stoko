import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../../inventory/domain/entities/inventory_item.dart';
import 'sales_product_card.dart';
import 'sales_product_grid.dart';

/// Cuerpo del catálogo vendible: la barra de búsqueda/filtros y el aviso de
/// sesión viajan como encabezado desplazable para evitar desbordes en pantallas bajas.
class SalesCatalogPane extends StatelessWidget {
  const SalesCatalogPane({
    super.key,
    required this.toolbar,
    required this.allItems,
    required this.sellableItems,
    required this.entries,
    required this.hasOpenSession,
    required this.onOpenSession,
    required this.onGoToCatalog,
    required this.onGoToInventory,
    required this.onClearFilters,
    required this.cartQuantityFor,
    required this.onAddPressed,
    required this.horizontalPadding,
  });

  final Widget toolbar;
  final List<InventoryItem> allItems;
  final List<InventoryItem> sellableItems;
  final List<SellableEntry> entries;
  final bool hasOpenSession;
  final VoidCallback? onOpenSession;
  final VoidCallback onGoToCatalog;
  final VoidCallback? onGoToInventory;
  final VoidCallback onClearFilters;
  final Quantity? Function(SellableEntry entry) cartQuantityFor;
  final ValueChanged<SellableEntry> onAddPressed;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!hasOpenSession && onOpenSession != null) ...[
          _SessionNotice(onStartSession: onOpenSession!),
          const SizedBox(height: AppInsets.sm),
        ],
        toolbar,
      ],
    );
    final padding = EdgeInsets.fromLTRB(
      horizontalPadding,
      context.pageTopPadding,
      horizontalPadding,
      AppInsets.xl,
    );

    final Widget? emptyState = switch (true) {
      _ when allItems.isEmpty => GenericEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Aún no hay productos registrados',
        subtitle:
            'Agrega tus productos en Inventario › Productos para poder vender.',
        actionLabel: 'Ir a productos',
        onAction: onGoToCatalog,
      ),
      _ when sellableItems.isEmpty => GenericEmptyState(
        icon: Icons.storefront_outlined,
        title: 'No hay productos disponibles en Venta',
        subtitle: 'Surté productos desde Bodega a Venta en Inventario › Existencias para poder venderlos.',
        actionLabel: onGoToInventory == null ? null : 'Ir a Existencias',
        onAction: onGoToInventory,
      ),
      _ when entries.isEmpty => GenericEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin productos coincidentes',
        subtitle: 'Prueba con otro término o limpia los filtros activos.',
        actionLabel: 'Limpiar filtros',
        onAction: onClearFilters,
      ),
      _ => null,
    };

    if (emptyState != null) {
      return ListView(
        padding: padding,
        children: [
          header,
          const SizedBox(height: AppInsets.md),
          emptyState,
        ],
      );
    }

    return SalesProductGrid(
      header: header,
      entries: entries,
      cartQuantityFor: cartQuantityFor,
      onAddPressed: onAddPressed,
      padding: padding,
    );
  }
}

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
            child: GenericEmptyState(
              icon: Icons.point_of_sale_outlined,
              title: 'Selecciona o crea un punto de servicio',
              subtitle: 'Necesitas un punto de servicio activo para registrar y consultar ventas.',
              actionLabel: 'Ir a puntos de servicio',
              onAction: onGoToServicePoints,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionNotice extends StatelessWidget {
  const _SessionNotice({required this.onStartSession});

  final VoidCallback onStartSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final custom = context.customColors;
    final accent = custom.feedbackWarning;
    final isLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    final compact = context.isCompact;

    final actionButton = TextButton(
      onPressed: onStartSession,
      style: TextButton.styleFrom(
        foregroundColor: accent,
        padding: const EdgeInsets.symmetric(horizontal: AppInsets.sm),
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      child: const Text('Iniciar sesión'),
    );

    final label = Text(
      compact ? 'Sin sesión activa' : 'Sin sesión activa para vender',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.md,
        vertical: AppInsets.xs,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.field),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: isLargeText
          ? Wrap(
              spacing: AppInsets.sm,
              runSpacing: AppInsets.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.schedule_outlined, size: 18, color: accent),
                label,
                actionButton,
              ],
            )
          : Row(
              children: [
                Icon(Icons.schedule_outlined, size: 18, color: accent),
                const SizedBox(width: AppInsets.sm),
                Expanded(child: label),
                const SizedBox(width: AppInsets.xs),
                actionButton,
              ],
            ),
    );
  }
}
