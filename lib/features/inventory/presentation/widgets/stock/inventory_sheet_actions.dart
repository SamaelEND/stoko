import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../domain/entities/product_variant.dart';
import '../../cubit/catalogs_cubit.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/entities/movement_type.dart';
import '../../cubit/inventory_cubit.dart';
import 'allocate_variant_stock_dialog.dart';
import 'movement_bottom_sheet.dart';
import '../quick_sale_sheet.dart';

/// Ejecuta una operación directa (Compra o Surtir) desde la cabecera de Existencias.
Future<void> runInventoryDirectOperation({
  required BuildContext context,
  required String servicePointId,
  required List<InventoryItem> items,
  required List<Person> activePeople,
  required MovementType type,
  VoidCallback? onGoToPeople,
}) async {
  final saved = await showQuickSaleSheet(
    context: context,
    servicePointId: servicePointId,
    items: items,
    people: activePeople,
    type: type,
    onSubmit: context.read<InventoryCubit>().registerMovement,
    onGoToPeople: onGoToPeople,
  );
  if (saved == true && context.mounted) {
    context.showNotificationSuccess(
      message: type == MovementType.purchase
          ? 'Compra registrada.'
          : 'Surtido a Venta registrado.',
    );
  }
}

/// Abre la hoja de movimiento rápido para un producto (y variante inicial opcional).
Future<void> runInventoryQuickMovement({
  required BuildContext context,
  required String servicePointId,
  required InventoryItem item,
  required MovementType type,
  required List<Person> activePeople,
  ProductVariant? initialVariant,
  VoidCallback? onGoToPeople,
}) async {
  final invCubit = context.read<InventoryCubit>();
  final saved = await showMovementBottomSheet(
    context: context,
    servicePointId: servicePointId,
    item: item,
    type: type,
    people: activePeople,
    initialVariant: initialVariant,
    onSubmit: invCubit.registerMovement,
    onAllocateFromGeneral: invCubit.allocateGeneralStockToVariant,
    onGoToPeople: onGoToPeople,
  );
  if (saved == true && context.mounted) {
    context.showNotificationSuccess(message: 'Movimiento registrado.');
  }
}

/// Abre el diálogo de reparto desde stock general hacia una variante.
Future<void> runAllocateGeneralToVariant({
  required BuildContext context,
  required String servicePointId,
  required InventoryItem item,
  ProductVariant? initialTargetVariant,
}) async {
  final saved = await showAllocateVariantStockDialog(
    context: context,
    servicePointId: servicePointId,
    item: item,
    initialTargetVariant: initialTargetVariant,
    onSubmit: context.read<InventoryCubit>().allocateGeneralStockToVariant,
  );
  if (saved == true && context.mounted) {
    context.showNotificationSuccess(
      message: 'Existencias traspasadas a la variante.',
    );
  }
}

/// Activa o desactiva `trackStockByVariant` de un producto y recarga Existencias.
Future<String?> runToggleTrackStockByVariant({
  required BuildContext context,
  required String servicePointId,
  required String productId,
  required bool enabled,
}) async {
  final catalogsCubit = context.read<CatalogsCubit>();
  final invCubit = context.read<InventoryCubit>();
  final error = await catalogsCubit.setProductTrackStockByVariant(
    productId: productId,
    enabled: enabled,
  );
  if (error != null) {
    if (context.mounted) {
      context.showNotificationError(message: error);
    }
    return error;
  }
  await invCubit.loadForServicePoint(servicePointId);
  if (context.mounted) {
    context.showNotificationSuccess(
      message: enabled
          ? 'Existencias por variante activadas.'
          : 'Existencias por variante desactivadas.',
    );
  }
  return null;
}

/// Regresa todas las existencias de las variantes hacia el stock general del producto.
Future<String?> runConsolidateVariantsToGeneral({
  required BuildContext context,
  required String servicePointId,
  required String productId,
}) async {
  final error = await context
      .read<InventoryCubit>()
      .consolidateVariantsToGeneral(
        servicePointId: servicePointId,
        productId: productId,
      );
  if (context.mounted) {
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: 'Existencias de variantes regresadas a General.',
      );
    }
  }
  return error;
}
