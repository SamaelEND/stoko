import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/app_speed_dial_fab.dart';
import '../../../../core/presentation/widgets/card_grid.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/extensions/notification_utils.dart';
import '../../../../core/utils/responsive.dart';
import '../../domain/entities/service_point.dart';
import '../cubit/service_points_cubit.dart';
import '../cubit/service_points_state.dart';
import '../widgets/create_service_point_dialog.dart';
import '../widgets/rename_service_point_dialog.dart';
import '../widgets/service_point_card.dart';

enum _PointStatusFilter { all, active, closed }

/// Vista principal de selector e historial de Puntos de Servicio.
class ServicePointsView extends StatefulWidget {
  const ServicePointsView({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  State<ServicePointsView> createState() => _ServicePointsViewState();
}

class _ServicePointsViewState extends State<ServicePointsView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _PointStatusFilter _statusFilter = _PointStatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount => _statusFilter == _PointStatusFilter.all ? 0 : 1;

  Future<void> _openCreateDialog(
    BuildContext context,
    List<ServicePoint> existingPoints,
  ) async {
    final cubit = context.read<ServicePointsCubit>();
    final created = await showCreateServicePointDialog(
      context: context,
      existingPoints: existingPoints,
      onLoadCandidates: cubit.loadCarryOverCandidates,
      onSave: cubit.createServicePoint,
    );
    if (created == true && context.mounted) {
      context.showNotificationSuccess(
        message: 'Punto de servicio creado y activado.',
      );
    }
  }

  Future<void> _openRenameDialog(
    BuildContext context,
    ServicePoint point,
  ) async {
    final cubit = context.read<ServicePointsCubit>();
    final saved = await showRenameServicePointDialog(
      context: context,
      servicePoint: point,
      onSave: (newName) =>
          cubit.renameServicePoint(servicePointId: point.id, name: newName),
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(message: 'Nombre del punto actualizado.');
    }
  }

  Future<void> _confirmClosePoint(
    BuildContext context,
    ServicePoint point,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Cerrar punto de servicio',
      message:
          'Al cerrar "${point.name}" ya no podrás registrar movimientos en este punto, pero podrás consultar su historial y arrastrar su sobrante.',
      confirmLabel: 'Cerrar punto',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final error = await context.read<ServicePointsCubit>().closeServicePoint(
      point.id,
    );
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(message: 'Punto de servicio cerrado.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServicePointsCubit, ServicePointsState>(
      builder: (context, state) {
        if (state.status == ServicePointsStatus.initial ||
            state.status == ServicePointsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == ServicePointsStatus.failure) {
          return GenericEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'No se pudieron cargar los puntos de servicio',
            subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<ServicePointsCubit>().loadAll(),
            isError: true,
          );
        }

        final nameById = <String, String>{
          for (final point in state.servicePoints) point.id: point.name,
        };
        final query = _searchQuery.trim().toLowerCase();
        final filtered = state.servicePoints
            .where((point) {
              if (_statusFilter == _PointStatusFilter.active &&
                  !point.isActive) {
                return false;
              }
              if (_statusFilter == _PointStatusFilter.closed &&
                  point.isActive) {
                return false;
              }
              if (query.isNotEmpty) {
                return point.name.toLowerCase().contains(query);
              }
              return true;
            })
            .toList(growable: false);

        final compact = context.isCompact;
        final countLabel = filtered.length == 1 ? 'punto' : 'puntos';
        final toolbar = AppListToolbar(
          activeFilters: [
            if (_statusFilter != _PointStatusFilter.all)
              AppActiveFilterChip(
                label: _statusFilter == _PointStatusFilter.active
                    ? 'Activos'
                    : 'Cerrados',
                onRemove: () =>
                    setState(() => _statusFilter = _PointStatusFilter.all),
              ),
          ],
          onClearFilters: () =>
              setState(() => _statusFilter = _PointStatusFilter.all),
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar punto de servicio',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: _activeFilterCount,
            sheetTitle: 'Filtrar puntos',
            contentBuilder: (filterContext, close) {
              return StatefulBuilder(
                builder: (context, setPanelState) {
                  return AppFilterPanelFrame(
                    title: 'Filtros',
                    activeCount: _activeFilterCount,
                    filteredCount: filtered.length,
                    totalCount: state.servicePoints.length,
                    onClearAll: () {
                      setState(() => _statusFilter = _PointStatusFilter.all);
                      setPanelState(() {});
                    },
                    onClose: close,
                    children: [
                      const AppFilterSectionLabel(label: 'Estado'),
                      const SizedBox(height: AppInsets.sm),
                      AppFilterSegmentedBar<_PointStatusFilter>(
                        selected: _statusFilter,
                        options: const [
                          (_PointStatusFilter.all, 'Todos'),
                          (_PointStatusFilter.active, 'Activos'),
                          (_PointStatusFilter.closed, 'Cerrados'),
                        ],
                        onChanged: (value) {
                          setState(() => _statusFilter = value);
                          setPanelState(() {});
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          floatingActionButton: compact
              ? AppSpeedDialFab(
                  heroTag: 'fab_service_points',
                  isDisabled: state.isSubmitting,
                  actions: [
                    AppSpeedDialAction(
                      icon: Icons.add_location_alt_outlined,
                      label: 'Nuevo punto',
                      onTap: () =>
                          _openCreateDialog(context, state.servicePoints),
                    ),
                  ],
                )
              : null,
          body: Column(
            children: [
              if (widget.showHeader)
                AppPageHeader(
                  sectionLabel: 'Configuración',
                  title: 'Puntos de servicio',
                  showServicePointPill: false,
                  subtitle: '${filtered.length} $countLabel',
                  actions: [
                    if (!compact)
                      FilledButton.icon(
                        onPressed: state.isSubmitting
                            ? null
                            : () => _openCreateDialog(
                                context,
                                state.servicePoints,
                              ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Agregar'),
                      ),
                  ],
                ),
              Expanded(
                child: ContentBounds(
                  child: CardGrid(
                    header: toolbar,
                    itemCount: filtered.length,
                    emptyState: state.servicePoints.isEmpty
                        ? GenericEmptyState(
                            icon: Icons.storefront_outlined,
                            title: 'Aún no hay puntos de servicio',
                            subtitle: 'Crea un punto de servicio para comenzar a controlar Bodega y Venta en tu jornada.',
                            actionLabel: 'Crear punto',
                            onAction: () =>
                                _openCreateDialog(context, state.servicePoints),
                          )
                        : GenericEmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'Sin resultados',
                            subtitle: 'Ningún punto de servicio coincide con los filtros actuales.',
                            actionLabel: 'Limpiar filtros',
                            onAction: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _statusFilter = _PointStatusFilter.all;
                              });
                            },
                          ),
                    horizontalCard: (context, index) =>
                        _buildCard(context, filtered[index], state, nameById),
                    verticalCard: (context, index) =>
                        _buildCard(context, filtered[index], state, nameById),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    ServicePoint point,
    ServicePointsState state,
    Map<String, String> nameById,
  ) {
    return ServicePointCard(
      servicePoint: point,
      isSelected: state.activePointId == point.id,
      isBusy: state.isSubmitting,
      originPointName: point.originPointId != null
          ? nameById[point.originPointId!]
          : null,
      onSelect: () =>
          context.read<ServicePointsCubit>().selectActivePoint(point.id),
      onRename: () => _openRenameDialog(context, point),
      onClose: () => _confirmClosePoint(context, point),
    );
  }
}
