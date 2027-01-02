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
import '../../domain/entities/variant_attribute.dart';
import '../../domain/repositories/variants_repository.dart';
import '../cubit/catalogs_cubit.dart';
import '../cubit/catalogs_state.dart';
import '../widgets/variant_attribute_form_dialog.dart';

/// Vista CRUD del catálogo global de atributos y valores de variantes
/// (ej. Color, Talla, Tipo, Tamaño, Medida).
class VariantsView extends StatefulWidget {
  const VariantsView({super.key, this.onGoToServicePoints});

  final VoidCallback? onGoToServicePoints;

  @override
  State<VariantsView> createState() => _VariantsViewState();
}

class _VariantsViewState extends State<VariantsView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount => _showInactive ? 1 : 0;

  Future<void> _openAttributeForm(
    BuildContext context, {
    VariantAttribute? attribute,
  }) async {
    final cubit = context.read<CatalogsCubit>();
    final saved = await showVariantAttributeFormDialog(
      context: context,
      initialAttribute: attribute,
      onSave:
          ({
            required String name,
            String? description,
            required List<String> initialValues,
            required bool isActive,
          }) {
            if (attribute == null) {
              return cubit.createVariantAttribute(
                CreateVariantAttributeParams(
                  name: name,
                  description: description,
                  initialValues: initialValues,
                  isActive: isActive,
                ),
              );
            }
            return cubit.updateVariantAttribute(
              UpdateVariantAttributeParams(
                id: attribute.id,
                name: name,
                description: description,
                isActive: isActive,
              ),
            );
          },
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(
        message: attribute == null
            ? 'Atributo de variante creado.'
            : 'Atributo de variante actualizado.',
      );
    }
  }

  Future<void> _openValueForm(
    BuildContext context, {
    required VariantAttribute attribute,
    VariantAttributeValue? value,
  }) async {
    final cubit = context.read<CatalogsCubit>();
    final saved = await showVariantValueFormDialog(
      context: context,
      attributeName: attribute.name,
      initialValue: value,
      onSave: (name, isActive) {
        if (value == null) {
          return cubit.createVariantAttributeValue(
            CreateVariantAttributeValueParams(
              attributeId: attribute.id,
              name: name,
              isActive: isActive,
            ),
          );
        }
        return cubit.updateVariantAttributeValue(
          UpdateVariantAttributeValueParams(
            id: value.id,
            name: name,
            isActive: isActive,
          ),
        );
      },
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(
        message: value == null ? 'Valor agregado.' : 'Valor actualizado.',
      );
    }
  }

  Future<void> _toggleAttributeActive(
    BuildContext context,
    VariantAttribute attribute,
  ) async {
    final willDeactivate = attribute.isActive;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: willDeactivate ? 'Desactivar atributo' : 'Activar atributo',
      message: willDeactivate
          ? '¿Deseas desactivar "${attribute.name}"? Dejará de ofrecerse al crear nuevas variantes, pero las existentes se conservan.'
          : '¿Deseas reactivar "${attribute.name}"?',
      confirmLabel: willDeactivate ? 'Desactivar' : 'Activar',
      isDestructive: willDeactivate,
    );
    if (!confirmed || !context.mounted) return;
    final error = await context
        .read<CatalogsCubit>()
        .toggleVariantAttributeActive(attribute);
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: willDeactivate ? 'Atributo desactivado.' : 'Atributo activo.',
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
            title: 'No se pudieron cargar las variantes',
            subtitle: state.errorMessage ?? 'Ocurrió un error al leer la base.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<CatalogsCubit>().loadAll(),
            isError: true,
          );
        }

        final query = _searchQuery.trim().toLowerCase();
        final filtered = state.variantAttributes
            .where((attr) {
              if (!_showInactive && !attr.isActive) return false;
              if (query.isEmpty) return true;
              final inValues = attr.values.any(
                (v) => v.name.toLowerCase().contains(query),
              );
              return attr.name.toLowerCase().contains(query) ||
                  (attr.description?.toLowerCase().contains(query) ?? false) ||
                  inValues;
            })
            .toList(growable: false);

        final compact = context.isCompact;
        final countLabel = filtered.length == 1 ? 'atributo' : 'atributos';
        final toolbar = AppListToolbar(
          count: filtered.length,
          countLabel: countLabel,
          subtitle: 'Catálogo global',
          showCounter: !compact,
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar atributo o valor',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: _activeFilterCount,
            sheetTitle: 'Filtrar variantes',
            contentBuilder: (filterContext, close) {
              return StatefulBuilder(
                builder: (context, setPanelState) {
                  return AppFilterPanelFrame(
                    title: 'Filtros',
                    activeCount: _activeFilterCount,
                    filteredCount: filtered.length,
                    totalCount: state.variantAttributes.length,
                    onClearAll: () {
                      setState(() => _showInactive = false);
                      setPanelState(() {});
                    },
                    onClose: close,
                    children: [
                      const AppFilterSectionLabel(label: 'VISIBILIDAD'),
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

        final emptyState = filtered.isEmpty
            ? GenericEmptyState(
                icon: Icons.style_outlined,
                title: query.isNotEmpty
                    ? 'Sin coincidencias'
                    : 'Sin atributos de variante',
                subtitle: query.isNotEmpty
                    ? 'No se encontraron atributos ni valores con "$query".'
                    : 'Crea atributos como Color, Talla, Tipo o Medida para detallar tus productos.',
                actionLabel: query.isNotEmpty
                    ? 'Limpiar búsqueda'
                    : 'Crear atributo',
                onAction: () {
                  if (query.isNotEmpty) {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  } else {
                    _openAttributeForm(context);
                  }
                },
              )
            : null;

        Widget buildCard(BuildContext ctx, int index) {
          final attr = filtered[index];
          return _VariantAttributeCard(
            attribute: attr,
            showInactiveValues: _showInactive,
            onEdit: () => _openAttributeForm(ctx, attribute: attr),
            onToggleActive: () => _toggleAttributeActive(ctx, attr),
            onAddValue: () => _openValueForm(ctx, attribute: attr),
            onEditValue: (val) =>
                _openValueForm(ctx, attribute: attr, value: val),
          );
        }

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          floatingActionButton: compact
              ? AppSpeedDialFab(
                  heroTag: 'fab_variants',
                  isDisabled: state.isSubmitting,
                  actions: [
                    AppSpeedDialAction(
                      icon: Icons.add_rounded,
                      label: 'Nuevo atributo',
                      onTap: () => _openAttributeForm(context),
                    ),
                  ],
                )
              : null,
          body: Column(
            children: [
              AppPageHeader(
                sectionLabel: 'Inventario',
                title: 'Variantes',
                showServicePointPill: false,
                subtitle: compact
                    ? 'Catálogo global · ${filtered.length} $countLabel'
                    : null,
                onManageServicePoints: widget.onGoToServicePoints,
                actions: [
                  if (!compact)
                    FilledButton.icon(
                      onPressed: state.isSubmitting
                          ? null
                          : () => _openAttributeForm(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Nuevo atributo'),
                    ),
                ],
              ),
              Expanded(
                child: ContentBounds(
                  child: CardGrid(
                    header: toolbar,
                    itemCount: emptyState != null ? 0 : filtered.length,
                    emptyState: emptyState,
                    horizontalCard: buildCard,
                    verticalCard: buildCard,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VariantAttributeCard extends StatelessWidget {
  const _VariantAttributeCard({
    required this.attribute,
    required this.showInactiveValues,
    required this.onEdit,
    required this.onToggleActive,
    required this.onAddValue,
    required this.onEditValue,
  });

  final VariantAttribute attribute;
  final bool showInactiveValues;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onAddValue;
  final ValueChanged<VariantAttributeValue> onEditValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final visibleValues = showInactiveValues
        ? attribute.values
        : attribute.activeValues;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppInsets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppInsets.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            attribute.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (!attribute.isActive)
                            Chip(
                              label: const Text('Inactivo'),
                              visualDensity: VisualDensity.compact,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                        ],
                      ),
                      if (attribute.hasDescription) ...[
                        const SizedBox(height: AppInsets.xs),
                        Text(
                          attribute.description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Editar atributo',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: attribute.isActive ? 'Desactivar' : 'Activar',
                  onPressed: onToggleActive,
                  icon: Icon(
                    attribute.isActive
                        ? Icons.toggle_on_rounded
                        : Icons.toggle_off_outlined,
                    color: attribute.isActive
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppInsets.md),
            Wrap(
              spacing: AppInsets.sm,
              runSpacing: AppInsets.sm,
              children: [
                for (final value in visibleValues)
                  ActionChip(
                    label: Text(
                      value.isActive ? value.name : '${value.name} (inactivo)',
                    ),
                    onPressed: () => onEditValue(value),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Agregar valor'),
                  onPressed: onAddValue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
