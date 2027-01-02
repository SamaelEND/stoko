import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../people/domain/entities/person.dart';
import '../../cubit/sale_cart_cubit.dart';
import '../../cubit/sale_cart_state.dart';
import 'sale_cart_customer_field.dart';
import 'sale_cart_line_list.dart';

/// Abre el bottom sheet móvil con el desglose editable de la venta en curso.
Future<void> showSaleCartSheet({
  required BuildContext context,
  required SaleCartCubit cubit,
  required List<Person> people,
  required bool hasOpenSession,
  required bool isSubmitting,
  required VoidCallback onCheckout,
  required VoidCallback? onStartSession,
}) {
  return showAppBottomSheet<void>(
    context: context,
    builder: (sheetContext) => BlocProvider<SaleCartCubit>.value(
      value: cubit,
      child: _SaleCartSheetContent(
        people: people,
        hasOpenSession: hasOpenSession,
        isSubmitting: isSubmitting,
        onCheckout: onCheckout,
        onStartSession: onStartSession,
      ),
    ),
  );
}

class _SaleCartSheetContent extends StatelessWidget {
  const _SaleCartSheetContent({
    required this.people,
    required this.hasOpenSession,
    required this.isSubmitting,
    required this.onCheckout,
    required this.onStartSession,
  });

  final List<Person> people;
  final bool hasOpenSession;
  final bool isSubmitting;
  final VoidCallback onCheckout;
  final VoidCallback? onStartSession;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleCartCubit, SaleCartState>(
      builder: (context, state) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final cubit = context.read<SaleCartCubit>();
        final canConfirm = hasOpenSession
            ? state.canCheckout && !isSubmitting
            : state.hasItems && onStartSession != null;

        void closeAndRun(VoidCallback action) {
          Navigator.of(context).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) => action());
        }

        Widget? clearAction;
        if (!state.isEmpty) {
          clearAction = Tooltip(
            message: 'Vaciar carrito',
            child: TextButton(
              onPressed: isSubmitting ? null : cubit.clear,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppInsets.sm),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Vaciar'),
            ),
          );
        }

        return AppModalLayout(
          title: 'Carrito (${state.itemCount})',
          subtitle: 'Revisa cantidades antes de registrar la venta.',
          headerAction: clearAction,
          confirmText: hasOpenSession ? 'Registrar venta' : 'Iniciar sesión',
          confirmIcon: hasOpenSession
              ? Icons.point_of_sale_rounded
              : Icons.play_circle_outline_rounded,
          onConfirm: canConfirm
              ? () => closeAndRun(hasOpenSession ? onCheckout : onStartSession!)
              : null,
          isSubmitting: isSubmitting,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppInsets.xl),
                  child: Text(
                    'El carrito está vacío.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                )
              else ...[
                if (people.isNotEmpty) ...[
                  SaleCartCustomerField(
                    people: people,
                    selectedPersonId: state.personId,
                    enabled: !isSubmitting,
                    onPersonSelected: cubit.selectPerson,
                  ),
                  const SizedBox(height: AppInsets.md),
                ],
                SaleCartLineList(
                  lines: state.lines,
                  enabled: !isSubmitting,
                  onIncrement: (lineKey) {
                    final error = cubit.incrementKey(lineKey);
                    if (error != null) {
                      context.showNotificationError(message: error);
                    }
                  },
                  onDecrement: (lineKey) {
                    final error = cubit.decrementKey(lineKey);
                    if (error != null) {
                      context.showNotificationError(message: error);
                    }
                  },
                  onRemove: cubit.removeLineKey,
                ),
                if (state.hasInsufficientStock) ...[
                  Text(
                    'Ajusta las líneas con stock insuficiente para continuar.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppInsets.sm),
                ],
                const Divider(),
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
                if (!hasOpenSession) ...[
                  const SizedBox(height: AppInsets.sm),
                  Text(
                    'Inicia una sesión de trabajo para registrar la venta.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
