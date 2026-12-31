import 'package:material_ui/material_ui.dart';

/// Expone la acción para abrir el `Drawer` del shell móvil desde vistas hijas
/// que renderizan su propia cabecera (`AppPageHeader`).
class MobileShellDrawerScope extends InheritedWidget {
  const MobileShellDrawerScope({
    super.key,
    required this.onOpenDrawer,
    required super.child,
  });

  final VoidCallback onOpenDrawer;

  static VoidCallback? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<MobileShellDrawerScope>()
        ?.onOpenDrawer;
  }

  @override
  bool updateShouldNotify(MobileShellDrawerScope oldWidget) =>
      onOpenDrawer != oldWidget.onOpenDrawer;
}

/// Botón hamburguesa de 48×48 dp conectado al `Drawer` del shell móvil.
class MobileDrawerButton extends StatelessWidget {
  const MobileDrawerButton({super.key});

  @override
  Widget build(BuildContext context) {
    final openDrawer = MobileShellDrawerScope.maybeOf(context);
    if (openDrawer == null) return const SizedBox.shrink();

    return IconButton(
      onPressed: openDrawer,
      tooltip: 'Abrir menú',
      icon: const Icon(Icons.menu_rounded),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
