import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../people/domain/entities/person.dart';
import '../../cubit/sale_cart_state.dart';
import 'sale_cart_customer_field.dart';
import 'sale_cart_line_list.dart';

/// Panel lateral derecho del carrito para tablet/escritorio. Solo se muestra
/// cuando hay al menos una línea en la venta en curso.
class SaleCartPanel extends StatelessWidget {
  const SaleCartPanel({
    super.key,
    required this.state,
    required this.people,
    required this.enabled,
    required this.isSubmitting,
    required this.hasOpenSession,
    required this.onCheckout,
    required this.onStartSession,
    required this.onClear,
    required this.onPersonSelected,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final SaleCartState state;
  final List<Person> people;
  final bool enabled;
  final bool isSubmitting;
  final bool hasOpenSession;
  final VoidCallback onCheckout;
  final VoidCallback? onStartSession;
  final VoidCallback onClear;
  final ValueChanged<String?> onPersonSelected;
  final ValueChanged<String> onIncrement;
  final ValueChanged<String> onDecrement;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final canConfirm = hasOpenSession
        ? state.canCheckout && enabled && !isSubmitting
        : onStartSession != null && state.hasItems;

    return ColoredBox(
      color: colors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppInsets.lg,
              AppInsets.md,
              AppInsets.sm,
              AppInsets.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Carrito (${state.itemCount})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: enabled && state.hasItems ? onClear : null,
                  child: const Text('Vaciar'),
                ),
              ],
            ),
          ),
          if (people.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppInsets.lg,
                0,
                AppInsets.lg,
                AppInsets.sm,
              ),
              child: SaleCartCustomerField(
                people: people,
                selectedPersonId: state.personId,
                enabled: enabled,
                onPersonSelected: onPersonSelected,
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppInsets.md),
              child: SaleCartLineList(
                lines: state.lines,
                enabled: enabled,
                onIncrement: onIncrement,
                onDecrement: onDecrement,
                onRemove: onRemove,
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppInsets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      Formatters.formatMoney(state.total),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                if (state.hasInsufficientStock) ...[
                  const SizedBox(height: AppInsets.sm),
                  Text(
                    'Ajusta las líneas con stock insuficiente para continuar.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (!hasOpenSession) ...[
                  const SizedBox(height: AppInsets.sm),
                  Text(
                    'Inicia una sesión de trabajo para registrar la venta.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppInsets.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: canConfirm
                        ? (hasOpenSession ? onCheckout : onStartSession)
                        : null,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            hasOpenSession
                                ? Icons.point_of_sale_rounded
                                : Icons.play_circle_outline_rounded,
                            size: 18,
                          ),
                    label: Text(
                      hasOpenSession ? 'Registrar venta' : 'Iniciar sesión',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
