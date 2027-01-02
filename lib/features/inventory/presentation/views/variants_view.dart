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
import '../widgets/variants/variant_attribute_card.dart';
import '../widgets/variants/variant_attribute_form_dialog.dart';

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
    if (value != null && value.isSystem) {
      await _toggleValueActive(context, value);
      return;
    }
    final cubit = context.read<CatalogsCubit>();
    final saved = await showVariantValueFormDialog(
      context: context,
      attributeName: attribute.name,
      initialValue: value,
      onSave: (name, isActive) async {
        if (value == null) {
          return cubit.createVariantAttributeValue(
            CreateVariantAttributeValueParams(
              attributeId: attribute.id,
              name: name,
              isActive: isActive,
            ),
          );
        }
        final nameChanged =
            name.trim().toLowerCase() != value.name.trim().toLowerCase();
        if (nameChanged) {
          final usage = await cubit.getVariantAttributeValueUsage(value.id);
          if (usage.variantCount > 0 && context.mounted) {
            final vLabel = usage.variantCount == 1 ? 'variante' : 'variantes';
            final pLabel = usage.productCount == 1 ? 'producto' : 'productos';
            final confirmed = await showAppConfirmDialog(
              context: context,
              title: 'Actualizar nombre en uso',
              message:
                  '"${value.name}" se usa en ${usage.variantCount} $vLabel de ${usage.productCount} $pLabel.\n\n'
                  'Al cambiarlo a "${name.trim()}", el nuevo nombre se reflejará en Productos, Existencias y Ventas. '
                  'La bitácora conservará el nombre histórico por auditoría.\n\n'
                  '¿Deseas continuar?',
              confirmLabel: 'Actualizar',
            );
            if (!confirmed) return 'Operación cancelada.';
          }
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

  Future<void> _toggleValueActive(
    BuildContext context,
    VariantAttributeValue value,
  ) async {
    final willDeactivate = value.isActive;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: willDeactivate ? 'Desactivar valor' : 'Activar valor',
      message: willDeactivate
          ? '"${value.name}" es un valor del sistema y no se puede editar. ¿Deseas desactivarlo? Las variantes existentes se conservan.'
          : '¿Deseas reactivar el valor del sistema "${value.name}"?',
      confirmLabel: willDeactivate ? 'Desactivar' : 'Activar',
      isDestructive: willDeactivate,
    );
    if (!confirmed || !context.mounted) return;
    final error = await context
        .read<CatalogsCubit>()
        .toggleVariantAttributeValueActive(value);
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: willDeactivate ? 'Valor desactivado.' : 'Valor activo.',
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
          return VariantAttributeCard(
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
                subtitle: '${filtered.length} $countLabel',
                onManageServicePoints: widget.onGoToServicePoints,
                actions: [
                  if (!compact)
                    FilledButton.icon(
                      onPressed: state.isSubmitting
                          ? null
                          : () => _openAttributeForm(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Agregar'),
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
