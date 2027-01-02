import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/presentation/widgets/app_data_table_card.dart';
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
import '../../domain/entities/person.dart';
import '../../../inventory/domain/repositories/catalogs_repository.dart';
import '../../../inventory/presentation/cubit/catalogs_cubit.dart';
import '../../../inventory/presentation/cubit/catalogs_state.dart';
import '../../../inventory/presentation/widgets/catalog_cards.dart';
import '../widgets/person_form_dialog.dart';

/// Vista CRUD para alta rápida y gestión del catálogo de personal.
class PeopleView extends StatefulWidget {
  const PeopleView({super.key, this.onGoToServicePoints});

  final VoidCallback? onGoToServicePoints;

  @override
  State<PeopleView> createState() => _PeopleViewState();
}

class _PeopleViewState extends State<PeopleView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount => _showInactive ? 1 : 0;

  Future<void> _openForm(BuildContext context, {Person? person}) async {
    final cubit = context.read<CatalogsCubit>();
    final saved = await showPersonFormDialog(
      context: context,
      initialPerson: person,
      onSave: (name, alias, canAttend, isActive) {
        if (person == null) {
          return cubit.createPerson(
            CreatePersonParams(
              name: name,
              alias: alias,
              canAttend: canAttend,
              isActive: isActive,
            ),
          );
        }
        return cubit.updatePerson(
          UpdatePersonParams(
            id: person.id,
            name: name,
            alias: alias,
            canAttend: canAttend,
            isActive: isActive,
          ),
        );
      },
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(
        message: person == null ? 'Persona agregada.' : 'Persona actualizada.',
      );
    }
  }

  Future<void> _toggleActive(BuildContext context, Person person) async {
    final willDeactivate = person.isActive;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: willDeactivate ? 'Desactivar persona' : 'Activar persona',
      message: willDeactivate
          ? '¿Deseas desactivar a "${person.displayName}"? Dejará de aparecer en nuevos consumos o ventas, pero conservará su historial.'
          : '¿Deseas reactivar a "${person.displayName}"? Volverá a estar disponible para asignar consumos y ventas.',
      confirmLabel: willDeactivate ? 'Desactivar' : 'Activar',
      isDestructive: willDeactivate,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<CatalogsCubit>().togglePersonActive(
      person,
    );
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: willDeactivate ? 'Persona desactivada.' : 'Persona activa.',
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
            title: 'No se pudo cargar el personal',
            subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<CatalogsCubit>().loadAll(),
            isError: true,
          );
        }

        final query = _searchQuery.trim().toLowerCase();
        final filtered = state.people
            .where((person) {
              if (!_showInactive && !person.isActive) return false;
              if (query.isNotEmpty) {
                final aliasMatch =
                    person.alias?.toLowerCase().contains(query) ?? false;
                return person.name.toLowerCase().contains(query) || aliasMatch;
              }
              return true;
            })
            .toList(growable: false);

        final countLabel = filtered.length == 1 ? 'persona' : 'personas';
        final toolbar = AppListToolbar(
          activeFilters: [
            if (_showInactive)
              AppActiveFilterChip(
                label: 'Todos',
                onRemove: () => setState(() => _showInactive = false),
              ),
          ],
          onClearFilters: () => setState(() => _showInactive = false),
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar persona',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: _activeFilterCount,
            sheetTitle: 'Filtrar personal',
            contentBuilder: (filterContext, close) {
              return StatefulBuilder(
                builder: (context, setPanelState) {
                  return AppFilterPanelFrame(
                    title: 'Filtros',
                    activeCount: _activeFilterCount,
                    filteredCount: filtered.length,
                    totalCount: state.people.length,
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
                          (false, 'Solo activos'),
                          (true, 'Todos'),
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

        final compact = context.isCompact;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          floatingActionButton: compact
              ? AppSpeedDialFab(
                  heroTag: 'fab_people',
                  isDisabled: state.isSubmitting,
                  actions: [
                    AppSpeedDialAction(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Nueva persona',
                      onTap: () => _openForm(context),
                    ),
                  ],
                )
              : null,
          body: Column(
            children: [
              AppPageHeader(
                sectionLabel: 'Operación',
                title: 'Personal',
                subtitle: '${filtered.length} $countLabel',
                showServicePointPill: false,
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
    required List<Person> filtered,
  }) {
    Widget? emptyState;
    if (state.people.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.people_outline_rounded,
        title: 'Aún no hay personal registrado',
        subtitle:
            'Agrega nombres para etiquetar rápido consumos internos o ventas.',
        actionLabel: 'Agregar persona',
        onAction: () => _openForm(context),
      );
    } else if (filtered.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados',
        subtitle: 'Ninguna persona coincide con tu búsqueda.',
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
          emptyState ?? _buildTable(context, filtered, state.isSubmitting),
        ],
      );
    }

    Widget buildCard(BuildContext context, int index) {
      final person = filtered[index];
      return PersonCard(
        person: person,
        isBusy: state.isSubmitting,
        onEdit: () => _openForm(context, person: person),
        onToggleActive: () => _toggleActive(context, person),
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

  Widget _buildTable(BuildContext context, List<Person> people, bool isBusy) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDataTableCard(
      columnSpacing: AppInsets.xl,
      columns: const [
        DataColumn(label: Text('Nombre')),
        DataColumn(label: Text('Alias')),
        DataColumn(label: Text('Estado')),
        DataColumn(label: Text('Acciones')),
      ],
      rows: people
          .map(
            (person) => DataRow(
              cells: [
                DataCell(
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppInsets.sm),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: Text(
                        person.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Text(
                      person.hasAlias ? person.alias! : '—',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                DataCell(CatalogStatusBadge(isActive: person.isActive)),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar persona',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: isBusy
                            ? null
                            : () => _openForm(context, person: person),
                      ),
                      IconButton(
                        tooltip: person.isActive
                            ? 'Desactivar persona'
                            : 'Activar persona',
                        icon: Icon(
                          person.isActive
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: person.isActive
                              ? colors.error
                              : colors.primary,
                        ),
                        onPressed: isBusy
                            ? null
                            : () => _toggleActive(context, person),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
          .toList(growable: false),
    );
  }
}
