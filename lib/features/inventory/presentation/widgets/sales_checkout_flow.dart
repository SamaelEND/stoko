import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/utils/extensions/notification_utils.dart';
import '../../../../core/utils/formatters.dart';
import '../../../catalogs/domain/entities/variant_attribute.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../cubit/sale_cart_cubit.dart';
import '../cubit/sale_cart_state.dart';
import 'sale_add_to_cart_dialog.dart';
import 'sales_product_card.dart';

/// Abre el diálogo de cantidad/detalle y agrega el ítem al carrito si se confirma.
Future<void> runAddToCartFlow({
  required BuildContext context,
  required SaleCartCubit cartCubit,
  required SellableEntry entry,
  required List<VariantAttribute> optionalAttributes,
}) async {
  final alreadyInCart = cartCubit.state.quantityInCartFor(
    entry.item.product.id,
    variantId: entry.item.product.trackStockByVariant
        ? entry.variant?.id
        : null,
  );
  final result = await showSaleAddToCartDialog(
    context: context,
    item: entry.item,
    variant: entry.variant,
    alreadyInCart: alreadyInCart,
    optionalAttributes: optionalAttributes,
  );
  if (result == null || !context.mounted) return;
  final error = cartCubit.addItem(
    entry.item,
    result.quantity,
    variant: entry.variant,
    selectedDetail: result.selectedDetail,
  );
  if (error != null) {
    context.showNotificationError(message: error);
  }
}

/// Construye el [RegisterSaleRequest] desde las líneas actuales del carrito.
RegisterSaleRequest buildRegisterSaleRequest({
  required int servicePointId,
  required SaleCartState cart,
  DateTime? createdAt,
}) {
  return RegisterSaleRequest(
    servicePointId: servicePointId,
    personId: cart.personId,
    lines: [
      for (final line in cart.lines)
        RegisterSaleLineRequest(
          product: line.product,
          variant: line.variant,
          variantLabel: line.variantDisplayLabel,
          quantity: line.quantity,
          unitPrice: line.unitPrice,
        ),
    ],
    createdAt: createdAt ?? DateTime.now(),
  );
}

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
      .map((line) {
        final variantSuffix = line.variantDisplayLabel == null
            ? ''
            : ' (${line.variantDisplayLabel})';
        return '${line.quantity.format(allowDecimals: line.product.allowDecimals)} '
            '${line.product.baseUnit} × ${line.product.name}$variantSuffix — '
            '${Formatters.formatMoney(line.subtotal)}';
      })
      .join('\n');
  final usesWarehouse = cart.lines.any((l) => l.usesWarehouseStock);
  final warehouseNote = usesWarehouse
      ? '\n\nNota: se traspasará automáticamente desde Bodega el faltante de Venta.'
      : '';
  final message =
      '$linesText\n\nTotal: ${Formatters.formatMoney(cart.total)}\n'
      'Cliente: $customerName$warehouseNote';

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
