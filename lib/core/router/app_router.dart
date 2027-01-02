import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/backup/presentation/cubit/backup_cubit.dart';
import '../../features/inventory/presentation/cubit/catalogs_cubit.dart';
import '../../features/inventory/presentation/cubit/catalogs_state.dart';
import '../../features/people/presentation/views/people_view.dart';
import '../../features/expenses/presentation/cubit/expenses_cubit.dart';
import '../../features/expenses/presentation/views/expenses_hub_view.dart';
import '../../features/inventory/presentation/cubit/inventory_cubit.dart';
import '../../features/sales/presentation/cubit/sale_cart_cubit.dart';
import '../../features/inventory/presentation/views/inventory_hub_view.dart';
import '../../features/sales/presentation/views/sales_view.dart';
import '../../features/reports/presentation/cubit/reports_cubit.dart';
import '../../features/reports/presentation/views/reports_view.dart';
import '../../features/service_points/presentation/cubit/service_points_cubit.dart';
import '../../features/settings/presentation/views/settings_view.dart';
import '../di/injection.dart';
import '../presentation/widgets/app_desktop_sidebar.dart';
import '../presentation/widgets/mobile_shell_drawer.dart';
import '../utils/responsive.dart';
import 'app_navigation_routes.dart';

const List<AppNavDestination> _destinations = [
  AppNavDestination(
    label: 'Ventas',
    route: AppNavigationRoutes.sales,
    icon: Icons.point_of_sale_outlined,
    selectedIcon: Icons.point_of_sale_rounded,
  ),
  AppNavDestination(
    label: 'Inventario',
    route: AppNavigationRoutes.inventory,
    icon: Icons.warehouse_outlined,
    selectedIcon: Icons.warehouse_rounded,
    children: [
      AppNavDestination(
        label: 'Existencias',
        route: AppNavigationRoutes.inventoryStock,
        icon: Icons.warehouse_outlined,
        selectedIcon: Icons.warehouse_rounded,
      ),
      AppNavDestination(
        label: 'Productos',
        route: AppNavigationRoutes.inventoryCatalog,
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2_rounded,
      ),
      AppNavDestination(
        label: 'Presentaciones',
        route: AppNavigationRoutes.inventoryPresentations,
        icon: Icons.view_module_outlined,
        selectedIcon: Icons.view_module_rounded,
      ),
      AppNavDestination(
        label: 'Variantes',
        route: AppNavigationRoutes.inventoryVariants,
        icon: Icons.style_outlined,
        selectedIcon: Icons.style_rounded,
      ),
      AppNavDestination(
        label: 'Categorías',
        route: AppNavigationRoutes.inventoryCategories,
        icon: Icons.category_outlined,
        selectedIcon: Icons.category_rounded,
      ),
    ],
  ),
  AppNavDestination(
    label: 'Gastos',
    route: AppNavigationRoutes.expenses,
    icon: Icons.payments_outlined,
    selectedIcon: Icons.payments_rounded,
    children: [
      AppNavDestination(
        label: 'Gastos',
        route: AppNavigationRoutes.expensesList,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
      ),
      AppNavDestination(
        label: 'Categorías',
        route: AppNavigationRoutes.expensesCategories,
        icon: Icons.category_outlined,
        selectedIcon: Icons.category_rounded,
      ),
    ],
  ),
  AppNavDestination(
    label: 'Personal',
    route: AppNavigationRoutes.people,
    icon: Icons.people_outline_rounded,
    selectedIcon: Icons.people_rounded,
  ),
  AppNavDestination(
    label: 'Reportes',
    route: AppNavigationRoutes.reports,
    icon: Icons.assessment_outlined,
    selectedIcon: Icons.assessment_rounded,
    children: [
      AppNavDestination(
        label: 'Corte',
        route: AppNavigationRoutes.reportsReconciliation,
        icon: Icons.fact_check_outlined,
        selectedIcon: Icons.fact_check_rounded,
      ),
      AppNavDestination(
        label: 'Ventas',
        route: AppNavigationRoutes.reportsSales,
        icon: Icons.point_of_sale_outlined,
        selectedIcon: Icons.point_of_sale_rounded,
      ),
      AppNavDestination(
        label: 'Bitácora',
        route: AppNavigationRoutes.reportsLog,
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
      ),
      AppNavDestination(
        label: 'Consumos',
        route: AppNavigationRoutes.reportsConsumption,
        icon: Icons.restaurant_outlined,
        selectedIcon: Icons.restaurant_rounded,
      ),
    ],
  ),
];

const AppNavDestination _settingsDestination = AppNavDestination(
  label: 'Ajustes',
  route: AppNavigationRoutes.settings,
  icon: Icons.settings_outlined,
  selectedIcon: Icons.settings_rounded,
);

/// Construye el [GoRouter] principal de Stoko con un único shell adaptable
/// (sidebar fijo en escritorio/tablet y el mismo sidebar en `Drawer` para móvil).
GoRouter buildAppRouter({
  String initialLocation = AppNavigationRoutes.sales,
  InventoryCubit? inventoryCubit,
  ReportsCubit? reportsCubit,
  CatalogsCubit? catalogsCubit,
  ServicePointsCubit? servicePointsCubit,
  BackupCubit? backupCubit,
  ExpensesCubit? expensesCubit,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return ValueListenableBuilder<int>(
            valueListenable: databaseEpoch,
            builder: (context, epoch, _) {
              return KeyedSubtree(
                key: ValueKey<int>(epoch),
                child: MultiBlocProvider(
                  providers: [
                    if (servicePointsCubit != null)
                      BlocProvider<ServicePointsCubit>.value(
                        value: servicePointsCubit,
                      )
                    else
                      BlocProvider<ServicePointsCubit>(
                        create: (_) => getIt<ServicePointsCubit>()..loadAll(),
                      ),
                    if (catalogsCubit != null)
                      BlocProvider<CatalogsCubit>.value(value: catalogsCubit)
                    else
                      BlocProvider<CatalogsCubit>(
                        create: (_) => getIt<CatalogsCubit>()..loadAll(),
                      ),
                    if (inventoryCubit != null)
                      BlocProvider<InventoryCubit>.value(value: inventoryCubit)
                    else
                      BlocProvider<InventoryCubit>(
                        create: (_) => getIt<InventoryCubit>(),
                      ),
                    if (expensesCubit != null)
                      BlocProvider<ExpensesCubit>.value(value: expensesCubit)
                    else
                      BlocProvider<ExpensesCubit>(
                        create: (_) => getIt<ExpensesCubit>(),
                      ),
                    BlocProvider<SaleCartCubit>(
                      create: (_) => getIt<SaleCartCubit>(),
                    ),
                    if (reportsCubit != null)
                      BlocProvider<ReportsCubit>.value(value: reportsCubit)
                    else
                      BlocProvider<ReportsCubit>(
                        create: (_) => getIt<ReportsCubit>(),
                      ),
                    if (backupCubit != null)
                      BlocProvider<BackupCubit>.value(value: backupCubit)
                    else
                      BlocProvider<BackupCubit>(
                        create: (_) => getIt<BackupCubit>()..loadInfo(),
                      ),
                  ],
                  child: BlocListener<CatalogsCubit, CatalogsState>(
                    listenWhen: (previous, current) =>
                        previous.isSubmitting &&
                        !current.isSubmitting &&
                        current.status == CatalogsStatus.loaded,
                    listener: (context, _) {
                      context.read<InventoryCubit>().reloadCurrentPoint();
                    },
                    child: _AppAdaptiveShell(
                      currentLocation: state.uri.toString(),
                      child: child,
                    ),
                  ),
                ),
              );
            },
          );
        },
        routes: [
          GoRoute(
            path: AppNavigationRoutes.sales,
            builder: (context, state) => SalesView(
              onGoToServicePoints: () =>
                  context.go(AppNavigationRoutes.servicePoints),
              onGoToCatalog: () =>
                  context.go(AppNavigationRoutes.inventoryCatalog),
              onGoToInventory: () =>
                  context.go(AppNavigationRoutes.inventoryStock),
              onOpenSalesHistory: () =>
                  context.go(AppNavigationRoutes.reportsSales),
              onGoToPeople: () => context.go(AppNavigationRoutes.people),
            ),
          ),
          GoRoute(
            path: AppNavigationRoutes.inventory,
            builder: (context, state) => InventoryHubView(
              initialSection: InventorySection.fromQuery(
                state.uri.queryParameters[AppNavigationRoutes
                    .inventorySectionParam],
              ),
              onGoToServicePoints: () =>
                  context.go(AppNavigationRoutes.servicePoints),
              onOpenReportLog: () => context.go(AppNavigationRoutes.reportsLog),
              onGoToPeople: () => context.go(AppNavigationRoutes.people),
            ),
          ),
          GoRoute(
            path: AppNavigationRoutes.expenses,
            builder: (context, state) => ExpensesHubView(
              initialSection: ExpenseSection.fromQuery(
                state.uri.queryParameters[AppNavigationRoutes
                    .expensesSectionParam],
              ),
              onGoToServicePoints: () =>
                  context.go(AppNavigationRoutes.servicePoints),
            ),
          ),
          GoRoute(
            path: AppNavigationRoutes.people,
            builder: (context, state) => PeopleView(
              onGoToServicePoints: () =>
                  context.go(AppNavigationRoutes.servicePoints),
            ),
          ),
          GoRoute(
            path: AppNavigationRoutes.reports,
            builder: (context, state) {
              return ReportsView(
                initialSection: ReportSection.fromQuery(
                  state.uri.queryParameters[AppNavigationRoutes
                      .reportsSectionParam],
                ),
                onGoToServicePoints: () =>
                    context.go(AppNavigationRoutes.servicePoints),
              );
            },
          ),
          GoRoute(
            path: AppNavigationRoutes.settings,
            builder: (context, state) => SettingsView(
              onBackToOperations: () =>
                  context.go(AppNavigationRoutes.inventory),
            ),
          ),
          GoRoute(
            path: AppNavigationRoutes.servicePoints,
            builder: (context, state) => SettingsView(
              initialSection: SettingsSection.servicePoints,
              onBackToOperations: () =>
                  context.go(AppNavigationRoutes.inventory),
            ),
          ),
          GoRoute(
            path: AppNavigationRoutes.backup,
            builder: (context, state) => SettingsView(
              initialSection: SettingsSection.backup,
              onBackToOperations: () =>
                  context.go(AppNavigationRoutes.inventory),
            ),
          ),
        ],
      ),
    ],
  );
}

class _AppAdaptiveShell extends StatefulWidget {
  const _AppAdaptiveShell({required this.currentLocation, required this.child});

  final String currentLocation;
  final Widget child;

  @override
  State<_AppAdaptiveShell> createState() => _AppAdaptiveShellState();
}

class _AppAdaptiveShellState extends State<_AppAdaptiveShell> {
  final GlobalKey<ScaffoldState> _mobileScaffoldKey =
      GlobalKey<ScaffoldState>();
  bool? _sidebarExtendedOverride;

  void _navigateTo(BuildContext context, String route) {
    if (_mobileScaffoldKey.currentState?.isDrawerOpen ?? false) {
      _mobileScaffoldKey.currentState?.closeDrawer();
    }
    GoRouter.maybeOf(context)?.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final basePath = widget.currentLocation.split('?').first;
    final isSettingsShell =
        basePath == AppNavigationRoutes.settings ||
        basePath == AppNavigationRoutes.servicePoints ||
        basePath == AppNavigationRoutes.backup;
    if (isSettingsShell) {
      return widget.child;
    }

    final screenClass = context.screenClass;
    final useMobileDrawer = context.isCompact;
    final defaultExtended =
        screenClass == ScreenClass.desktop ||
        screenClass == ScreenClass.monitor;
    final extendedSidebar = _sidebarExtendedOverride ?? defaultExtended;

    if (useMobileDrawer) {
      return Scaffold(
        key: _mobileScaffoldKey,
        drawer: Drawer(
          child: AppDesktopSidebar(
            destinations: _destinations,
            currentLocation: widget.currentLocation,
            onNavigate: (route) => _navigateTo(context, route),
            extended: true,
            inDrawer: true,
            footerDestination: _settingsDestination,
            onToggleExtended: () =>
                _mobileScaffoldKey.currentState?.closeDrawer(),
          ),
        ),
        body: MobileShellDrawerScope(
          onOpenDrawer: () => _mobileScaffoldKey.currentState?.openDrawer(),
          child: SafeArea(bottom: false, child: widget.child),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          AppDesktopSidebar(
            destinations: _destinations,
            currentLocation: widget.currentLocation,
            onNavigate: (route) => _navigateTo(context, route),
            extended: extendedSidebar,
            footerDestination: _settingsDestination,
            onToggleExtended: () => setState(() {
              _sidebarExtendedOverride = !extendedSidebar;
            }),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: SafeArea(left: false, child: widget.child)),
        ],
      ),
    );
  }
}
