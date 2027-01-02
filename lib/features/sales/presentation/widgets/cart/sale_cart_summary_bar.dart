import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../cubit/sale_cart_state.dart';

/// Barra fija inferior móvil con el resumen de la venta en curso.
class SaleCartSummaryBar extends StatelessWidget {
  const SaleCartSummaryBar({
    super.key,
    required this.state,
    required this.onTap,
  });

  final SaleCartState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final productsLabel = state.itemCount == 1
        ? '1 producto'
        : '${state.itemCount} productos';
    final showActionLabel = MediaQuery.textScalerOf(context).scale(1) <= 1.35;

    return Material(
      color: colors.surface,
      elevation: 6,
      child: InkWell(
        onTap: onTap,
        child: SafeArea(
          top: false,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(
              horizontal: AppInsets.lg,
              vertical: AppInsets.sm,
            ),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppInsets.sm),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadii.chip),
                  ),
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    size: 20,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppInsets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        productsLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        Formatters.formatMoney(state.total),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppInsets.sm),
                if (showActionLabel)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ver carrito',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: AppInsets.xs),
                      Icon(Icons.chevron_right_rounded, color: colors.primary),
                    ],
                  )
                else
                  Tooltip(
                    message: 'Ver carrito',
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: colors.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
