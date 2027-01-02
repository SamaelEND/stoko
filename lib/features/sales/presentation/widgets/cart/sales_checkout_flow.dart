import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../inventory/domain/entities/variant_attribute.dart';
import '../../../../inventory/domain/repositories/inventory_repository.dart';
import '../../cubit/sale_cart_cubit.dart';
import '../../cubit/sale_cart_state.dart';
import 'sale_add_to_cart_dialog.dart';
import '../catalog/sales_product_card.dart';

/// Abre el diálogo de cantidad/variantes/detalle vinculado al carrito en vivo.
Future<void> runAddToCartFlow({
  required BuildContext context,
  required SaleCartCubit cartCubit,
  required SellableEntry entry,
  required List<VariantAttribute> optionalAttributes,
}) {
  return showSaleAddToCartDialog(
    context: context,
    cartCubit: cartCubit,
    item: entry.item,
    optionalAttributes: optionalAttributes,
  );
}

/// Construye el [RegisterSaleRequest] desde las líneas actuales del carrito.
RegisterSaleRequest buildRegisterSaleRequest({
  required String servicePointId,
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
  final usesGeneral = cart.lines.any((l) => l.usesGeneralStock);
  final extraNotes = [
    if (usesWarehouse)
      'Se traspasará automáticamente desde Bodega el faltante de Venta.',
    if (usesGeneral) 'Se tomará automáticamente desde stock General el faltante de las variantes.',
  ];
  final warehouseNote = extraNotes.isEmpty
      ? ''
      : '\n\nNota: ${extraNotes.join(' ')}';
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

/// Banner compacto de aviso o error reutilizado en diálogos de Ventas.
class SaleNoticeBanner extends StatelessWidget {
  const SaleNoticeBanner({
    super.key,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.text,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppInsets.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: foreground),
          const SizedBox(width: AppInsets.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
