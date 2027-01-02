import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_navigation_routes.dart';
import '../../../../core/utils/responsive.dart';
import 'categories_view.dart';
import 'packages_view.dart';
import 'products_view.dart';
import 'variants_view.dart';
import 'inventory_dashboard_view.dart';

/// Sub-secciones del módulo Inventario sincronizadas entre el submenú del sidebar
/// en escritorio y la barra inferior (`NavigationBar`) en móvil.
enum InventorySection {
  stock,
  catalog,
  presentations,
  variants,
  categories;

  String get route => switch (this) {
    InventorySection.stock => AppNavigationRoutes.inventoryStock,
    InventorySection.catalog => AppNavigationRoutes.inventoryCatalog,
    InventorySection.presentations =>
      AppNavigationRoutes.inventoryPresentations,
    InventorySection.variants => AppNavigationRoutes.inventoryVariants,
    InventorySection.categories => AppNavigationRoutes.inventoryCategories,
  };

  static InventorySection fromQuery(String? value) => switch (value) {
    'catalog' => InventorySection.catalog,
    'presentations' => InventorySection.presentations,
    'variants' => InventorySection.variants,
    'categories' => InventorySection.categories,
    _ => InventorySection.stock,
  };
}

/// Contenedor del módulo Inventario (Existencias, Productos, Presentaciones y
/// Categorías):
/// - En escritorio/tablet: muestra solo la sección activa (navegada desde el sidebar).
/// - En móvil/compacto: agrega `NavigationBar` inferior con las 4 sub-secciones.
class InventoryHubView extends StatefulWidget {
  const InventoryHubView({
    super.key,
    this.initialSection = InventorySection.stock,
    required this.onGoToServicePoints,
    required this.onOpenReportLog,
    this.onGoToPeople,
  });

  final InventorySection initialSection;
  final VoidCallback onGoToServicePoints;
  final VoidCallback onOpenReportLog;
  final VoidCallback? onGoToPeople;

  @override
  State<InventoryHubView> createState() => _InventoryHubViewState();
}

class _InventoryHubViewState extends State<InventoryHubView> {
  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.warehouse_outlined),
      selectedIcon: Icon(Icons.warehouse_rounded),
      label: 'Existencias',
    ),
    NavigationDestination(
      icon: Icon(Icons.inventory_2_outlined),
      selectedIcon: Icon(Icons.inventory_2_rounded),
      label: 'Productos',
    ),
    NavigationDestination(
      icon: Icon(Icons.view_module_outlined),
      selectedIcon: Icon(Icons.view_module_rounded),
      label: 'Empaques',
      tooltip: 'Presentaciones',
    ),
    NavigationDestination(
      icon: Icon(Icons.style_outlined),
      selectedIcon: Icon(Icons.style_rounded),
      label: 'Variantes',
    ),
    NavigationDestination(
      icon: Icon(Icons.category_outlined),
      selectedIcon: Icon(Icons.category_rounded),
      label: 'Categorías',
    ),
  ];

  late InventorySection _currentSection = widget.initialSection;

  @override
  void didUpdateWidget(covariant InventoryHubView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection &&
        _currentSection != widget.initialSection) {
      _currentSection = widget.initialSection;
    }
  }

  void _selectSection(InventorySection section) {
    if (_currentSection == section) return;
    setState(() => _currentSection = section);
    GoRouter.maybeOf(context)?.go(section.route);
  }

  @override
  Widget build(BuildContext context) {
    final stack = IndexedStack(
      index: _currentSection.index,
      children: [
        InventoryDashboardView(
          onGoToServicePoints: widget.onGoToServicePoints,
          onGoToProducts: () => _selectSection(InventorySection.catalog),
          onOpenReportLog: widget.onOpenReportLog,
          onGoToPeople: widget.onGoToPeople,
        ),
        ProductsView(
          onGoToCategories: () => _selectSection(InventorySection.categories),
          onGoToPresentations: () =>
              _selectSection(InventorySection.presentations),
          onGoToVariants: () => _selectSection(InventorySection.variants),
          onGoToServicePoints: widget.onGoToServicePoints,
        ),
        PackagesView(onGoToServicePoints: widget.onGoToServicePoints),
        VariantsView(onGoToServicePoints: widget.onGoToServicePoints),
        CategoriesView(onGoToServicePoints: widget.onGoToServicePoints),
      ],
    );

    if (context.isCompact) {
      final isPhone = MediaQuery.sizeOf(context).width < 600;
      return Scaffold(
        body: SafeArea(bottom: false, child: stack),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentSection.index,
          labelBehavior: isPhone
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) =>
              _selectSection(InventorySection.values[index]),
          destinations: _destinations,
        ),
      );
    }

    return stack;
  }
}
