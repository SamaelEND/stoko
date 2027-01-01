import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/utils/extensions/notification_utils.dart';
import '../../../../core/utils/formatters.dart';
import '../cubit/sale_cart_state.dart';

/// Muestra el resumen de la venta en [showAppConfirmDialog] y, si se confirma,
/// ejecuta el registro atómico delegado por el llamador.
Future<bool> runSaleCheckoutFlow({
  required BuildContext context,
  required SaleCartState cart,
  required String customerName,
  required Future<String?> Function() onRegister,
}) async {
  if (cart.isEmpty) return false;
  if (cart.hasInsufficientStock) {
    context.showNotificationError(
      message: 'Ajusta las líneas con stock insuficiente para continuar.',
    );
    return false;
  }

  final linesText = cart.lines
      .map(
        (line) =>
            '${line.quantity.format(allowDecimals: line.product.allowDecimals)} '
            '${line.product.baseUnit} × ${line.product.name} — '
            '${Formatters.formatMoney(line.subtotal)}',
      )
      .join('\n');
  final message =
      '$linesText\n\nTotal: ${Formatters.formatMoney(cart.total)}\n'
      'Cliente: $customerName';

  final confirmed = await showAppConfirmDialog(
    context: context,
    title: 'Confirmar venta',
    message: message,
    confirmLabel: 'Registrar venta',
  );
  if (!confirmed || !context.mounted) return false;

  final error = await onRegister();
  if (!context.mounted) return false;
  if (error != null) {
    context.showNotificationError(message: error);
    return false;
  }
  return true;
}
