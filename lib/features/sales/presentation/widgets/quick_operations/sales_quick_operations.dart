import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../service_points/domain/entities/service_point.dart';
import '../../../../inventory/domain/entities/inventory_item.dart';
import '../../../../inventory/domain/entities/movement_type.dart';
import '../../../../inventory/presentation/cubit/inventory_cubit.dart';
import '../../../../inventory/presentation/widgets/quick_sale_sheet.dart';

/// Ejecuta Devolución de cliente o Uso interno con el modal existente y notifica el resultado.
Future<void> runSalesQuickOperation({
  required BuildContext context,
  required InventoryCubit inventoryCubit,
  required ServicePoint activePoint,
  required List<InventoryItem> items,
  required List<Person> people,
  required MovementType type,
  VoidCallback? onGoToPeople,
}) async {
  final saved = await showQuickSaleSheet(
    context: context,
    servicePointId: activePoint.id,
    items: items,
    people: people,
    type: type,
    onSubmit: inventoryCubit.registerMovement,
    onGoToPeople: onGoToPeople,
  );
  if (saved == true && context.mounted) {
    final message = switch (type) {
      MovementType.customerReturn => 'Devolución de cliente registrada.',
      MovementType.sale => 'Venta registrada correctamente.',
      _ => 'Uso interno registrado.',
    };
    context.showNotificationSuccess(message: message);
  }
}
