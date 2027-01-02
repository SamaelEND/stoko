import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/router/app_navigation_routes.dart';
import '../../../../core/utils/responsive.dart';
import '../../../inventory/presentation/cubit/catalogs_cubit.dart';
import '../../../inventory/presentation/cubit/inventory_cubit.dart';
import '../../../inventory/presentation/cubit/inventory_state.dart';
import '../../../service_points/presentation/cubit/service_points_cubit.dart';
import '../../../service_points/presentation/cubit/service_points_state.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../cubit/reports_cubit.dart';
import '../cubit/reports_state.dart';
import '../../domain/utils/sales_history_filter.dart';
import '../widgets/cuts/cut_hub_tab.dart';
import '../widgets/movement_log/movement_log_tab.dart';
import '../widgets/person_consumption/person_consumption_tab.dart';
import '../widgets/reports_header_actions.dart';
import '../widgets/sales_history/sales_history_tab.dart';

/// Sub-secciones del módulo Reportes sincronizadas entre el submenú del sidebar
/// en escritorio y la barra inferior (`NavigationBar`) en móvil.
enum ReportSection {
  reconciliation,
  sales,
  log,
  consumption;

  String get route => switch (this) {
    ReportSection.reconciliation => AppNavigationRoutes.reportsReconciliation,
    ReportSection.sales => AppNavigationRoutes.reportsSales,
    ReportSection.log => AppNavigationRoutes.reportsLog,
    ReportSection.consumption => AppNavigationRoutes.reportsConsumption,
  };

  String get title => switch (this) {
    ReportSection.reconciliation => 'Corte',
    ReportSection.sales => 'Historial de ventas',
    ReportSection.log => 'Bitácora',
    ReportSection.consumption => 'Consumos',
  };

  static ReportSection fromQuery(String? value) => switch (value) {
    'sales' => ReportSection.sales,
    'log' => ReportSection.log,
    'consumption' || 'personal' => ReportSection.consumption,
    _ => ReportSection.reconciliation,
  };
}

/// Vista unificada de Reportes con 3 sub-secciones: Corte (Por producto,
/// Por categoría y Cortes guardados), Bitácora y Consumos.
class ReportsView extends StatefulWidget {
  const ReportsView({
    super.key,
    this.initialSection = ReportSection.reconciliation,
    this.initialCutSegment = CutSegment.byProduct,
    required this.onGoToServicePoints,
  });

  final ReportSection initialSection;
  final CutSegment initialCutSegment;
  final VoidCallback onGoToServicePoints;

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  static const List<NavigationDestination> _mobileDestinations = [
    NavigationDestination(
      icon: Icon(Icons.fact_check_outlined),
      selectedIcon: Icon(Icons.fact_check_rounded),
      label: 'Corte',
    ),
    NavigationDestination(
      icon: Icon(Icons.point_of_sale_outlined),
      selectedIcon: Icon(Icons.point_of_sale_rounded),
      label: 'Ventas',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long_rounded),
      label: 'Bitácora',
    ),
    NavigationDestination(
      icon: Icon(Icons.restaurant_outlined),
      selectedIcon: Icon(Icons.restaurant_rounded),
      label: 'Consumos',
    ),
  ];

  late ReportSection _currentSection = widget.initialSection;
  late CutSegment _cutSegment = widget.initialCutSegment;
  String? _localPointId;
  String? _loadedPointId;
  WorkSessionFilter _consumptionSessionFilter = const WorkSessionFilter.all();

  @override
  void didUpdateWidget(covariant ReportsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection &&
        _currentSection != widget.initialSection) {
      _currentSection = widget.initialSection;
    }
  }

  void _selectSection(ReportSection section) {
    if (_currentSection == section) return;
    setState(() => _currentSection = section);
    GoRouter.maybeOf(context)?.go(section.route);
  }

  void _syncWithActivePoint(BuildContext context, String? targetId) {
    if (_loadedPointId == targetId) return;
    _loadedPointId = targetId;
    _consumptionSessionFilter = const WorkSessionFilter.all();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReportsCubit>().loadForServicePoint(targetId);
    });
  }

  String? _buildHeaderSubtitle(ReportsState state) {
    final report = state.reconciliation;
    if (report == null) return null;
    return switch (_currentSection) {
      ReportSection.reconciliation => switch (_cutSegment) {
        CutSegment.byProduct =>
          '${report.rows.length} ${report.rows.length == 1 ? 'producto' : 'productos'}',
        CutSegment.byCategory => 'Por categoría',
        CutSegment.history =>
          '${state.snapshots.length} ${state.snapshots.length == 1 ? 'corte' : 'cortes'}',
      },
      ReportSection.sales => () {
        final count = state.movementLog
            .where(
              (e) => SalesHistoryFilter.isSalesHistoryType(e.movement.type),
            )
            .length;
        return '$count ${count == 1 ? 'registro' : 'registros'}';
      }(),
      ReportSection.log =>
        '${state.movementLog.length} ${state.movementLog.length == 1 ? 'movimiento' : 'movimientos'}',
      ReportSection.consumption => () {
        final total = state.personConsumption.fold<int>(
          0,
          (acc, s) => acc + s.items.length,
        );
        return '$total ${total == 1 ? 'registro' : 'registros'}';
      }(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final servicePointsState = context.watch<ServicePointsCubit>().state;
    final catalogsState = context.watch<CatalogsCubit>().state;
    final reportsState = context.watch<ReportsCubit>().state;
    final effectiveId = _localPointId ?? servicePointsState.activePointId;
    final activePoint =
        servicePointsState.servicePoints
            .where((p) => p.id == effectiveId)
            .firstOrNull ??
        servicePointsState.activePoint;
    final compact = context.isCompact;

    _syncWithActivePoint(context, activePoint?.id);

    if (servicePointsState.status == ServicePointsStatus.initial ||
        servicePointsState.status == ServicePointsStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (activePoint == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            AppPageHeader(
              sectionLabel: 'Reportes',
              title: _currentSection.title,
              onManageServicePoints: widget.onGoToServicePoints,
            ),
            Expanded(
              child: ContentBounds(
                child: GenericEmptyState(
                  icon: Icons.assessment_outlined,
                  title: 'Selecciona o crea un punto de servicio',
                  subtitle: 'Elige un punto de servicio para consultar su Corte, Bitácora y Consumos.',
                  actionLabel: 'Ir a puntos de servicio',
                  onAction: widget.onGoToServicePoints,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final Widget content;
    if (reportsState.status == ReportsStatus.initial ||
        reportsState.status == ReportsStatus.loading ||
        reportsState.servicePointId != activePoint.id) {
      content = const Center(child: CircularProgressIndicator());
    } else if (reportsState.status == ReportsStatus.failure ||
        reportsState.reconciliation == null) {
      content = GenericEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'No se pudieron cargar los reportes',
        subtitle: reportsState.errorMessage ?? 'Ocurrió un error al calcular.',
        actionLabel: 'Reintentar',
        onAction: () =>
            context.read<ReportsCubit>().loadForServicePoint(activePoint.id),
        isError: true,
      );
    } else {
      final report = reportsState.reconciliation!;
      content = switch (_currentSection) {
        ReportSection.reconciliation => CutHubTab(
          report: report,
          categories: catalogsState.categories,
          snapshots: reportsState.snapshots,
          selectedSegment: _cutSegment,
          onSegmentChanged: (seg) => setState(() => _cutSegment = seg),
          onSaveSnapshot: context.read<ReportsCubit>().saveSnapshot,
          timezoneId: activePoint.timezone,
        ),
        ReportSection.sales => SalesHistoryTab(
          entries: reportsState.movementLog,
          categories: catalogsState.categories,
          people: catalogsState.people,
          workSessions: reportsState.workSessions,
          workShifts: reportsState.workShifts,
          timezoneId: activePoint.timezone,
          servicePointName: activePoint.name,
        ),
        ReportSection.log => MovementLogTab(
          entries: reportsState.movementLog,
          categories: catalogsState.categories,
          people: catalogsState.people,
          workSessions: reportsState.workSessions,
          workShifts: reportsState.workShifts,
          timezoneId: activePoint.timezone,
          servicePointName: activePoint.name,
        ),
        ReportSection.consumption => PersonConsumptionTab(
          summaries: reportsState.personConsumption,
          people: catalogsState.people,
          workSessions: reportsState.workSessions,
          workShifts: reportsState.workShifts,
          selectedSessionFilter: _consumptionSessionFilter,
          timezoneId: activePoint.timezone,
          onSessionFilterChanged: (filter) {
            setState(() => _consumptionSessionFilter = filter);
            final scope = filter.resolveSqlScope(reportsState.workShifts);
            context.read<ReportsCubit>().filterConsumptionBySession(
              servicePointId: activePoint.id,
              sessionIds: scope.fullSessionIds,
              shiftIds: scope.selectedShiftIds,
              onlyWithoutSession: filter.includeWithoutSession,
            );
          },
        ),
      };
    }

    final body = Column(
      children: [
        AppPageHeader(
          sectionLabel: 'Reportes',
          title: _currentSection.title,
          showServicePointPill: true,
          selectedServicePointId: activePoint.id,
          onServicePointSelected: (id) {
            if (id == activePoint.id) return;
            setState(() {
              _localPointId = id;
              _loadedPointId = id;
              _consumptionSessionFilter = const WorkSessionFilter.all();
            });
            context.read<ReportsCubit>().loadForServicePoint(id);
          },
          subtitle: _buildHeaderSubtitle(reportsState),
          actions: compact
              ? const []
              : ReportsHeaderActions.buildDesktopHeaderActions(
                  context,
                  section: _currentSection,
                  cutSegment: _cutSegment,
                  reportsState: reportsState,
                  categories: catalogsState.categories,
                  servicePointName: activePoint.name,
                  timezoneId: activePoint.timezone,
                ),
          trailing: compact
              ? ReportsHeaderActions.buildOverflowMenu(
                  context,
                  section: _currentSection,
                  cutSegment: _cutSegment,
                  reportsState: reportsState,
                  categories: catalogsState.categories,
                  servicePointName: activePoint.name,
                  timezoneId: activePoint.timezone,
                )
              : null,
          onManageServicePoints: widget.onGoToServicePoints,
        ),
        Expanded(child: content),
      ],
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<ServicePointsCubit, ServicePointsState>(
          listenWhen: (prev, curr) => prev.activePointId != curr.activePointId,
          listener: (context, _) {
            if (_localPointId != null) {
              setState(() => _localPointId = null);
            }
          },
        ),
        BlocListener<InventoryCubit, InventoryState>(
          listenWhen: (prev, curr) =>
              prev.recentMovements != curr.recentMovements ||
              prev.items != curr.items,
          listener: (context, _) {
            context.read<ReportsCubit>().loadForServicePoint(activePoint.id);
          },
        ),
      ],
      child: compact
          ? Scaffold(
              body: SafeArea(bottom: false, child: body),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _currentSection.index,
                labelBehavior: MediaQuery.sizeOf(context).width < 600
                    ? NavigationDestinationLabelBehavior.onlyShowSelected
                    : NavigationDestinationLabelBehavior.alwaysShow,
                onDestinationSelected: (index) =>
                    _selectSection(ReportSection.values[index]),
                destinations: _mobileDestinations,
              ),
            )
          : Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: body,
            ),
    );
  }
}
