import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/theme_controller.dart';
import 'app_sidebar_items.dart';
import 'stoko_logo.dart';

/// Destino del menú lateral unificado (soporta ítems simples y grupos desplegables).
final class AppNavDestination {
  const AppNavDestination({
    required this.label,
    required this.route,
    required this.icon,
    required this.selectedIcon,
    this.children = const [],
  });

  final String label;
  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final List<AppNavDestination> children;

  bool get hasChildren => children.isNotEmpty;
}

/// Sidebar unificado de Stoko:
/// - En escritorio/tablet se muestra fijo a la izquierda y colapsable.
/// - En móvil (`inDrawer: true`) se monta dentro del `Drawer` del shell con el mismo diseño.
class AppDesktopSidebar extends StatefulWidget {
  const AppDesktopSidebar({
    super.key,
    required this.destinations,
    required this.currentLocation,
    required this.onNavigate,
    required this.extended,
    required this.onToggleExtended,
    this.footerDestination,
    this.inDrawer = false,
  });

  final List<AppNavDestination> destinations;
  final String currentLocation;
  final ValueChanged<String> onNavigate;
  final bool extended;
  final VoidCallback onToggleExtended;
  final AppNavDestination? footerDestination;
  final bool inDrawer;

  @override
  State<AppDesktopSidebar> createState() => _AppDesktopSidebarState();
}

class _AppDesktopSidebarState extends State<AppDesktopSidebar> {
  String? _expandedGroup;

  @override
  void initState() {
    super.initState();
    _syncExpandedGroups();
  }

  @override
  void didUpdateWidget(covariant AppDesktopSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentLocation != widget.currentLocation) {
      _syncExpandedGroups();
    }
  }

  void _syncExpandedGroups() {
    for (final dest in widget.destinations) {
      if (dest.hasChildren && _isGroupActive(dest, widget.currentLocation)) {
        _expandedGroup = dest.label;
        return;
      }
    }
  }

  bool _isChildActive(AppNavDestination child, String location) {
    if (location == child.route) return true;
    final basePath = child.route.split('?').first;
    if (location == basePath &&
        child ==
            widget.destinations
                .firstWhere(
                  (d) => d.hasChildren && d.route == basePath,
                  orElse: () => child,
                )
                .children
                .firstOrNull) {
      return true;
    }
    return false;
  }

  bool _isGroupActive(AppNavDestination group, String location) {
    if (location == group.route || location.startsWith('${group.route}?')) {
      return true;
    }
    return group.children.any((c) => _isChildActive(c, location));
  }

  bool _isItemActive(AppNavDestination item, String location) {
    return location.split('?').first == item.route.split('?').first;
  }

  void _toggleGroup(String label) {
    setState(() {
      _expandedGroup = _expandedGroup == label ? null : label;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final effectiveExtended = widget.inDrawer ? true : widget.extended;
    final width = widget.inDrawer ? 280.0 : (effectiveExtended ? 248.0 : 80.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: width,
      color: colors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Evita RenderFlex overflow durante los frames intermedios de la animación de ancho.
          final showExpanded = effectiveExtended && constraints.maxWidth >= 180;
          return SafeArea(
            right: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    showExpanded ? AppInsets.lg : AppInsets.sm,
                    AppInsets.md,
                    AppInsets.sm,
                    AppInsets.md,
                  ),
                  child: Row(
                    mainAxisAlignment: showExpanded
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.center,
                    children: [
                      if (showExpanded)
                        Expanded(
                          child: Row(
                            children: [
                              const StokoLogo(size: 34),
                              const SizedBox(width: AppInsets.sm),
                              Expanded(
                                child: Text(
                                  'Stoko',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      IconButton(
                        tooltip: widget.inDrawer
                            ? 'Cerrar menú'
                            : (effectiveExtended
                                  ? 'Colapsar menú'
                                  : 'Expandir menú'),
                        onPressed: widget.onToggleExtended,
                        icon: Icon(
                          widget.inDrawer
                              ? Icons.close_rounded
                              : (effectiveExtended
                                    ? Icons.menu_open_rounded
                                    : Icons.menu_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                const SizedBox(height: AppInsets.sm),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppInsets.sm,
                      vertical: AppInsets.xs,
                    ),
                    itemCount: widget.destinations.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppInsets.xs),
                    itemBuilder: (context, index) {
                      final dest = widget.destinations[index];
                      if (dest.hasChildren) {
                        return CollapsibleSidebarGroup(
                          destination: dest,
                          isGroupActive: _isGroupActive(
                            dest,
                            widget.currentLocation,
                          ),
                          isOpen: _expandedGroup == dest.label,
                          extended: showExpanded,
                          isChildActive: (child) =>
                              _isChildActive(child, widget.currentLocation),
                          onToggle: () {
                            if (!showExpanded) {
                              widget.onNavigate(dest.children.first.route);
                            } else {
                              _toggleGroup(dest.label);
                            }
                          },
                          onNavigate: widget.onNavigate,
                        );
                      }
                      return SidebarNavItem(
                        destination: dest,
                        selected: _isItemActive(dest, widget.currentLocation),
                        extended: showExpanded,
                        onTap: () => widget.onNavigate(dest.route),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppInsets.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SidebarThemeToggle(extended: showExpanded),
                      if (widget.footerDestination != null) ...[
                        const SizedBox(height: AppInsets.xs),
                        SidebarNavItem(
                          destination: widget.footerDestination!,
                          selected: _isItemActive(
                            widget.footerDestination!,
                            widget.currentLocation,
                          ),
                          extended: showExpanded,
                          onTap: () => widget.onNavigate(
                            widget.footerDestination!.route,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Switch rápido de tema Claro / Oscuro en el footer del sidebar (arriba de Ajustes).
class _SidebarThemeToggle extends StatelessWidget {
  const _SidebarThemeToggle({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) {
        final isDark =
            mode == ThemeMode.dark ||
            (mode == ThemeMode.system && theme.brightness == Brightness.dark);
        void toggle() =>
            setAppThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);

        if (!extended) {
          return Tooltip(
            message: isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.button),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.button),
                onTap: toggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppInsets.xs,
                      vertical: AppInsets.sm,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_outlined,
                          size: 22,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppInsets.xs),
                        Text(
                          'Tema',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.button),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.button),
            onTap: toggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppInsets.md,
                  vertical: AppInsets.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_outlined,
                      size: 22,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppInsets.md),
                    Expanded(
                      child: Text(
                        'Modo oscuro',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Switch.adaptive(
                      value: isDark,
                      onChanged: (value) => setAppThemeMode(
                        value ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
