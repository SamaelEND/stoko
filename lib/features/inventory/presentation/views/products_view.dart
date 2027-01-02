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
import '../../domain/entities/category.dart';
import '../../domain/entities/package.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/catalogs_repository.dart';
import '../../domain/utils/product_sku_generator.dart';
import '../cubit/catalogs_cubit.dart';
import '../cubit/catalogs_state.dart';
import '../widgets/catalog_cards.dart';
import '../widgets/products/product_detail_sheet.dart';
import '../widgets/products/product_form_dialog.dart';
import '../widgets/products/product_actions.dart';
import '../widgets/products/products_table.dart';

/// Vista del catálogo global de productos con búsqueda, panel de filtros y alta/edición.
class ProductsView extends StatefulWidget {
  const ProductsView({
    super.key,
    required this.onGoToCategories,
    this.onGoToPresentations,
    this.onGoToVariants,
    this.onGoToServicePoints,
  });

  final VoidCallback onGoToCategories;
  final VoidCallback? onGoToPresentations;
  final VoidCallback? onGoToVariants;
  final VoidCallback? onGoToServicePoints;

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _selectedCategoryIds = const {};
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount =>
      (_selectedCategoryIds.isNotEmpty ? 1 : 0) + (_showInactive ? 1 : 0);

  Future<void> _openForm(
    BuildContext context,
    List<Category> categories, {
    Product? product,
  }) async {
    final cubit = context.read<CatalogsCubit>();
    final existingSkus = product == null
        ? await cubit.loadProductSkus()
        : const <String>[];
    if (!context.mounted) return;
    final saved = await showProductFormDialog(
      context: context,
      categories: categories,
      initialProduct: product,
      initialCategoryId: product == null
          ? cubit.state.lastSelectedProductCategoryId
          : null,
      existingSkus: existingSkus,
      onCategorySelected: product == null
          ? cubit.rememberProductCategory
          : null,
      onSave: (p) => product == null
          ? cubit.createProduct(
              CreateProductParams(
                categoryId: p.categoryId,
                sku: p.sku,
                name: p.name,
                baseUnit: p.baseUnit,
                allowDecimals: p.allowDecimals,
                isActive: p.isActive,
              ),
            )
          : cubit.updateProduct(
              UpdateProductParams(
                id: product.id,
                categoryId: p.categoryId,
                sku: p.sku,
                name: p.name,
                baseUnit: p.baseUnit,
                allowDecimals: p.allowDecimals,
                isActive: p.isActive,
              ),
            ),
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(
        message: product == null ? 'Producto creado.' : 'Producto actualizado.',
      );
    }
  }

  Future<void> _toggleActive(BuildContext context, Product product) async {
    final willDeactivate = product.isActive;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: willDeactivate ? 'Desactivar producto' : 'Activar producto',
      message: willDeactivate
          ? '¿Deseas desactivar "${product.name}"? Dejará de aparecer en búsquedas y registros nuevos, pero conservará su historial.'
          : '¿Deseas reactivar "${product.name}"? Volverá a estar disponible para registros e inventario.',
      confirmLabel: willDeactivate ? 'Desactivar' : 'Activar',
      isDestructive: willDeactivate,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<CatalogsCubit>().toggleProductActive(
      product,
    );
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: willDeactivate ? 'Producto desactivado.' : 'Producto activo.',
      );
    }
  }

  void _openDetail(
    BuildContext context,
    Product product,
    String categoryName,
    List<Category> formCategories,
    List<Package> catalogPackages,
  ) {
    showProductDetailSheet(
      context: context,
      product: product,
      categoryName: categoryName,
      onEdit: () => _openForm(context, formCategories, product: product),
      onEditSalePrice: () =>
          openProductSalePriceAction(context: context, product: product),
      onEditPackages: () => openProductPackagesAction(
        context: context,
        product: product,
        catalogPackages: catalogPackages,
        onManagePresentations: widget.onGoToPresentations,
      ),
      onEditVariants: () => openProductVariantsAction(
        context: context,
        product: product,
        catalogAttributes: context
            .read<CatalogsCubit>()
            .state
            .variantAttributes,
        onManageVariants: widget.onGoToVariants,
      ),
      onToggleActive: () => _toggleActive(context, product),
    );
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
            title: 'No se pudo cargar el catálogo',
            subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<CatalogsCubit>().loadAll(),
            isError: true,
          );
        }

        final categoryById = <String, Category>{
          for (final c in state.categories) c.id: c,
        };
        final selectableCategories = state.activeCategories;
        final normalizedQuery = _searchQuery.trim().toLowerCase();

        final filtered = state.products
            .where((product) {
              if (!_showInactive && !product.isActive) return false;
              if (_selectedCategoryIds.isNotEmpty &&
                  !_selectedCategoryIds.contains(product.categoryId)) {
                return false;
              }
              if (normalizedQuery.isNotEmpty) {
                final categoryName = categoryById[product.categoryId]?.name;
                return ProductSkuGenerator.matchesSearchTokens(
                  normalizedQuery,
                  [product.sku, product.name, product.baseUnit, categoryName],
                );
              }
              return true;
            })
            .toList(growable: false);

        final countByCategory = <String, int>{};
        for (final product in state.products) {
          if (!_showInactive && !product.isActive) continue;
          countByCategory[product.categoryId] =
              (countByCategory[product.categoryId] ?? 0) + 1;
        }

        final compact = context.isCompact;
        final countLabel = filtered.length == 1 ? 'producto' : 'productos';
        final toolbar = AppListToolbar(
          count: filtered.length,
          countLabel: countLabel,
          subtitle: 'Catálogo global',
          showCounter: !compact,
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar por SKU, producto o categoría',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: _activeFilterCount,
            sheetTitle: 'Filtrar productos',
            contentBuilder: (_, close) => StatefulBuilder(
              builder: (context, setPanelState) => AppFilterPanelFrame(
                title: 'Filtros',
                activeCount: _activeFilterCount,
                filteredCount: filtered.length,
                totalCount: state.products.length,
                onClearAll: () {
                  setState(() {
                    _selectedCategoryIds = const {};
                    _showInactive = false;
                  });
                  setPanelState(() {});
                },
                onClose: close,
                children: [
                  const AppFilterSectionLabel(label: 'VISIBILIDAD'),
                  const SizedBox(height: AppInsets.sm),
                  AppFilterSegmentedBar<bool>(
                    selected: _showInactive,
                    options: const [(false, 'Solo activos'), (true, 'Todos')],
                    onChanged: (value) {
                      setState(() => _showInactive = value);
                      setPanelState(() {});
                    },
                  ),
                  if (selectableCategories.isNotEmpty) ...[
                    const SizedBox(height: AppInsets.lg),
                    AppFilterSectionLabel(
                      label: 'CATEGORÍA',
                      actionLabel: _selectedCategoryIds.isNotEmpty
                          ? 'Todas'
                          : null,
                      onAction: () {
                        setState(() => _selectedCategoryIds = const {});
                        setPanelState(() {});
                      },
                    ),
                    const SizedBox(height: AppInsets.xs),
                    for (final category in selectableCategories)
                      AppFilterCheckRow(
                        label: category.name,
                        count: countByCategory[category.id] ?? 0,
                        checked: _selectedCategoryIds.contains(category.id),
                        onTap: () {
                          setState(() {
                            final next = {..._selectedCategoryIds};
                            if (!next.add(category.id)) {
                              next.remove(category.id);
                            }
                            _selectedCategoryIds = next;
                          });
                          setPanelState(() {});
                        },
                      ),
                  ],
                ],
              ),
            ),
          ),
        );

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          floatingActionButton: compact && selectableCategories.isNotEmpty
              ? AppSpeedDialFab(
                  heroTag: 'fab_products',
                  isDisabled: state.isSubmitting,
                  actions: [
                    AppSpeedDialAction(
                      icon: Icons.add_rounded,
                      label: 'Nuevo producto',
                      onTap: () => _openForm(context, selectableCategories),
                    ),
                  ],
                )
              : null,
          body: Column(
            children: [
              AppPageHeader(
                sectionLabel: 'Inventario',
                title: 'Productos',
                showServicePointPill: false,
                subtitle: compact
                    ? 'Catálogo global · ${filtered.length} $countLabel'
                    : null,
                onManageServicePoints: widget.onGoToServicePoints,
                actions: [
                  if (!compact && selectableCategories.isNotEmpty)
                    FilledButton.icon(
                      onPressed: state.isSubmitting
                          ? null
                          : () => _openForm(context, selectableCategories),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Nuevo producto'),
                    ),
                ],
              ),
              Expanded(
                child: ContentBounds(
                  child: _buildBody(
                    context,
                    toolbar,
                    state,
                    filtered,
                    categoryById,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    Widget header,
    CatalogsState state,
    List<Product> filtered,
    Map<String, Category> categoryById,
  ) {
    final selectableCategories = state.activeCategories;
    Widget? emptyState;
    if (state.categories.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.category_outlined,
        title: 'Primero crea una categoría',
        subtitle: 'Organiza tus productos o artículos por categoría (ej. Accesorios, Bebidas, Abarrotes) antes de darlos de alta.',
        actionLabel: 'Ir a categorías',
        onAction: widget.onGoToCategories,
      );
    } else if (state.products.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Aún no hay productos registrados',
        subtitle: 'Registra aquí tus productos una sola vez con su unidad y categoría; después puedes asignarles precio de venta y presentaciones.',
        actionLabel: selectableCategories.isEmpty ? null : 'Crear producto',
        onAction: selectableCategories.isEmpty
            ? null
            : () => _openForm(context, selectableCategories),
      );
    } else if (filtered.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados',
        subtitle: 'Prueba con otro término de búsqueda o limpia los filtros.',
        actionLabel: 'Limpiar filtros',
        onAction: () {
          _searchController.clear();
          setState(() {
            _searchQuery = '';
            _selectedCategoryIds = const {};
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
              ProductsDataTable(
                products: filtered,
                categoryById: categoryById,
                isBusy: state.isSubmitting,
                onSelectProduct: (product) => _openDetail(
                  context,
                  product,
                  categoryById[product.categoryId]?.name ?? 'Sin categoría',
                  _formCategoriesFor(
                    product,
                    categoryById,
                    selectableCategories,
                  ),
                  state.packages,
                ),
                onEditProduct: (product) => _openForm(
                  context,
                  _formCategoriesFor(
                    product,
                    categoryById,
                    selectableCategories,
                  ),
                  product: product,
                ),
                onEditSalePrice: (product) => openProductSalePriceAction(
                  context: context,
                  product: product,
                ),
                onEditPackages: (product) => openProductPackagesAction(
                  context: context,
                  product: product,
                  catalogPackages: state.packages,
                  onManagePresentations: widget.onGoToPresentations,
                ),
                onEditVariants: (product) => openProductVariantsAction(
                  context: context,
                  product: product,
                  catalogAttributes: state.variantAttributes,
                  onManageVariants: widget.onGoToVariants,
                ),
                onToggleActive: (product) => _toggleActive(context, product),
              ),
        ],
      );
    }

    Widget buildCard(BuildContext context, int index) {
      final product = filtered[index];
      final categoryName =
          categoryById[product.categoryId]?.name ?? 'Sin categoría';
      final formCategories = _formCategoriesFor(
        product,
        categoryById,
        selectableCategories,
      );
      return ProductCard(
        product: product,
        categoryName: categoryName,
        isBusy: state.isSubmitting,
        onTap: () => _openDetail(
          context,
          product,
          categoryName,
          formCategories,
          state.packages,
        ),
        onEdit: () => _openForm(context, formCategories, product: product),
        onEditSalePrice: () =>
            openProductSalePriceAction(context: context, product: product),
        onEditPackages: () => openProductPackagesAction(
          context: context,
          product: product,
          catalogPackages: state.packages,
          onManagePresentations: widget.onGoToPresentations,
        ),
        onToggleActive: () => _toggleActive(context, product),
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

  List<Category> _formCategoriesFor(
    Product product,
    Map<String, Category> categoryById,
    List<Category> selectableCategories,
  ) => [
    ...selectableCategories,
    if (categoryById[product.categoryId] case final c? when !c.isActive) c,
  ];
}
