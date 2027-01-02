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
import '../../domain/entities/package.dart';
import '../../domain/repositories/catalogs_repository.dart';
import '../cubit/catalogs_cubit.dart';
import '../cubit/catalogs_state.dart';
import '../widgets/packages/package_form_dialog.dart';
import '../widgets/packages/package_widgets.dart';

/// Vista CRUD del catálogo global de presentaciones reutilizables entre productos.
class PackagesView extends StatefulWidget {
  const PackagesView({super.key, this.onGoToServicePoints});

  final VoidCallback? onGoToServicePoints;

  @override
  State<PackagesView> createState() => _PackagesViewState();
}

class _PackagesViewState extends State<PackagesView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount => _showInactive ? 1 : 0;

  Future<void> _openForm(BuildContext context, {Package? package}) async {
    final cubit = context.read<CatalogsCubit>();
    final saved = await showPackageFormDialog(
      context: context,
      initialPackage: package,
      onSave: (name, description, isActive) {
        if (package == null) {
          return cubit.createPackage(
            CreatePackageParams(
              name: name,
              description: description,
              isActive: isActive,
            ),
          );
        }
        return cubit.updatePackage(
          UpdatePackageParams(
            id: package.id,
            name: name,
            description: description,
            isActive: isActive,
          ),
        );
      },
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(
        message: package == null
            ? 'Presentación creada.'
            : 'Presentación actualizada.',
      );
    }
  }

  Future<void> _toggleActive(BuildContext context, Package package) async {
    final willDeactivate = package.isActive;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: willDeactivate
          ? 'Desactivar presentación'
          : 'Activar presentación',
      message: willDeactivate
          ? '¿Deseas desactivar la presentación "${package.name}"? Dejará de ofrecerse al asignarla a productos, pero los productos que ya la usan la conservarán.'
          : '¿Deseas reactivar la presentación "${package.name}"? Volverá a estar disponible para asignarla a productos.',
      confirmLabel: willDeactivate ? 'Desactivar' : 'Activar',
      isDestructive: willDeactivate,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<CatalogsCubit>().togglePackageActive(
      package,
    );
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: willDeactivate
            ? 'Presentación desactivada.'
            : 'Presentación activa.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogsCubit, CatalogsState>(
      builder: (context, state) {
        if (state.status == CatalogsStatus.initial ||
            state.status == CatalogsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == CatalogsStatus.failure) {
          return GenericEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'No se pudieron cargar las presentaciones',
            subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<CatalogsCubit>().loadAll(),
            isError: true,
          );
        }

        final productCounts = <String, int>{};
        for (final product in state.products) {
          for (final pkg in product.packages) {
            productCounts[pkg.packageId] =
                (productCounts[pkg.packageId] ?? 0) + 1;
          }
        }

        final query = _searchQuery.trim().toLowerCase();
        final filtered = state.packages
            .where((pkg) {
              if (!_showInactive && !pkg.isActive) return false;
              if (query.isNotEmpty) {
                return pkg.name.toLowerCase().contains(query) ||
                    (pkg.description?.toLowerCase().contains(query) ?? false);
              }
              return true;
            })
            .toList(growable: false);

        final compact = context.isCompact;
        final countLabel = filtered.length == 1
            ? 'presentación'
            : 'presentaciones';
        final toolbar = AppListToolbar(
          activeFilters: [
            if (_showInactive)
              AppActiveFilterChip(
                label: 'Todas',
                onRemove: () => setState(() => _showInactive = false),
              ),
          ],
          onClearFilters: () => setState(() => _showInactive = false),
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar presentación',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: _activeFilterCount,
            sheetTitle: 'Filtrar presentaciones',
            contentBuilder: (filterContext, close) {
              return StatefulBuilder(
                builder: (context, setPanelState) {
                  return AppFilterPanelFrame(
                    title: 'Filtros',
                    activeCount: _activeFilterCount,
                    filteredCount: filtered.length,
                    totalCount: state.packages.length,
                    onClearAll: () {
                      setState(() => _showInactive = false);
                      setPanelState(() {});
                    },
                    onClose: close,
                    children: [
                      const AppFilterSectionLabel(label: 'Visibilidad'),
                      const SizedBox(height: AppInsets.sm),
                      AppFilterSegmentedBar<bool>(
                        selected: _showInactive,
                        options: const [
                          (false, 'Solo activas'),
                          (true, 'Todas'),
                        ],
                        onChanged: (value) {
                          setState(() => _showInactive = value);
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
                  heroTag: 'fab_packages',
                  isDisabled: state.isSubmitting,
                  actions: [
                    AppSpeedDialAction(
                      icon: Icons.add_rounded,
                      label: 'Nueva presentación',
                      onTap: () => _openForm(context),
                    ),
                  ],
                )
              : null,
          body: Column(
            children: [
              AppPageHeader(
                sectionLabel: 'Inventario',
                title: 'Presentaciones',
                showServicePointPill: false,
                subtitle: '${filtered.length} $countLabel',
                onManageServicePoints: widget.onGoToServicePoints,
                actions: [
                  if (!compact)
                    FilledButton.icon(
                      onPressed: state.isSubmitting
                          ? null
                          : () => _openForm(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Agregar'),
                    ),
                ],
              ),
              Expanded(
                child: ContentBounds(
                  child: _buildBody(
                    context: context,
                    header: toolbar,
                    state: state,
                    filtered: filtered,
                    productCounts: productCounts,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required Widget header,
    required CatalogsState state,
    required List<Package> filtered,
    required Map<String, int> productCounts,
  }) {
    Widget? emptyState;
    if (state.packages.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Aún no hay presentaciones',
        subtitle: 'Crea presentaciones como Caja, Paquete o Docena para reutilizarlas en varios productos.',
        actionLabel: 'Crear presentación',
        onAction: () => _openForm(context),
      );
    } else if (filtered.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados',
        subtitle: 'Ninguna presentación coincide con tu búsqueda.',
        actionLabel: 'Limpiar búsqueda',
        onAction: () {
          _searchController.clear();
          setState(() {
            _searchQuery = '';
            _showInactive = false;
          });
        },
      );
    }

    if (!context.isCompact) {
      return ListView(
        children: [
          header,
          const SizedBox(height: AppInsets.md),
          emptyState ??
              PackagesDataTable(
                packages: filtered,
                productCounts: productCounts,
                isBusy: state.isSubmitting,
                onEdit: (pkg) => _openForm(context, package: pkg),
                onToggleActive: (pkg) => _toggleActive(context, pkg),
              ),
        ],
      );
    }

    Widget buildCard(BuildContext context, int index) {
      final package = filtered[index];
      return PackageCard(
        package: package,
        productCount: productCounts[package.id] ?? 0,
        isBusy: state.isSubmitting,
        onEdit: () => _openForm(context, package: package),
        onToggleActive: () => _toggleActive(context, package),
      );
    }

    return CardGrid(
      header: header,
      itemCount: emptyState != null ? 0 : filtered.length,
      emptyState: emptyState,
      horizontalCard: buildCard,
      verticalCard: buildCard,
    );
  }
}
