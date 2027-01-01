import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_action_popover.dart';

/// Acciones de cabecera de escritorio de Ventas: acceso a Historial de ventas
/// en Reportes y menú de devoluciones, uso interno y control de sesión.
List<Widget> buildSalesDesktopHeaderActions({
  VoidCallback? onCustomerReturn,
  required VoidCallback? onInternalUse,
  VoidCallback? onOpenSalesHistory,
  VoidCallback? onSwitchShift,
  VoidCallback? onCloseSession,
}) {
  final menuActions = <AppPopoverAction>[
    if (onCustomerReturn != null)
      AppPopoverAction(
        icon: Icons.assignment_return_outlined,
        title: 'Devolución de cliente',
        onTap: onCustomerReturn,
      ),
    AppPopoverAction(
      icon: Icons.person_outline_rounded,
      title: 'Uso interno',
      onTap: onInternalUse,
    ),
    if (onSwitchShift != null)
      AppPopoverAction(
        icon: Icons.swap_horiz_rounded,
        title: 'Cambiar turno',
        onTap: onSwitchShift,
      ),
    if (onCloseSession != null)
      AppPopoverAction(
        icon: Icons.stop_circle_outlined,
        title: 'Cerrar sesión',
        onTap: onCloseSession,
        isDestructive: true,
      ),
  ];

  return [
    if (onOpenSalesHistory != null)
      OutlinedButton.icon(
        onPressed: onOpenSalesHistory,
        icon: const Icon(Icons.history_rounded, size: 18),
        label: const Text('Historial de ventas'),
      ),
    if (menuActions.isNotEmpty)
      AppActionPopover(
        headerLabel: 'Más opciones',
        actions: menuActions,
        triggerBuilder: (context, controller) => IconButton(
          tooltip: 'Más opciones',
          icon: const Icon(Icons.more_vert_rounded),
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
      ),
  ];
}

/// Menú móvil de acciones de Ventas (`⋮`) sin "Nueva venta" ni lista de ventas.
Widget buildSalesMobileOverflowMenu({
  VoidCallback? onCustomerReturn,
  required VoidCallback? onInternalUse,
  VoidCallback? onOpenSalesHistory,
  VoidCallback? onSwitchShift,
  VoidCallback? onCloseSession,
}) {
  return AppActionPopover(
    headerLabel: 'Acciones',
    actions: [
      if (onCustomerReturn != null)
        AppPopoverAction(
          icon: Icons.assignment_return_outlined,
          title: 'Devolución de cliente',
          onTap: onCustomerReturn,
        ),
      AppPopoverAction(
        icon: Icons.person_outline_rounded,
        title: 'Uso interno',
        onTap: onInternalUse,
      ),
      if (onOpenSalesHistory != null)
        AppPopoverAction(
          icon: Icons.history_rounded,
          title: 'Historial de ventas',
          onTap: onOpenSalesHistory,
        ),
      if (onSwitchShift != null)
        AppPopoverAction(
          icon: Icons.swap_horiz_rounded,
          title: 'Cambiar turno',
          onTap: onSwitchShift,
        ),
      if (onCloseSession != null)
        AppPopoverAction(
          icon: Icons.stop_circle_outlined,
          title: 'Cerrar sesión',
          onTap: onCloseSession,
          isDestructive: true,
        ),
    ],
    triggerBuilder: (context, controller) => IconButton(
      tooltip: 'Más opciones',
      icon: const Icon(Icons.more_vert_rounded),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
  );
}
