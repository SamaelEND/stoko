import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

/// Chip de filtro activo mostrado de izquierda a derecha en escritorio/tablet
/// junto a la barra de búsqueda dentro de [AppListToolbar].
final class AppActiveFilterChip {
  const AppActiveFilterChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;
}

/// Barra de herramientas de lista estándar de Stoko:
/// - En móvil (< 600 dp): búsqueda expandida + botón de filtros (con badge en esquina).
/// - En tablet/escritorio (>= 600 dp): chips de filtros activos de izquierda a derecha
///   con scroll horizontal + botón sutil "Limpiar", y a la derecha búsqueda de ancho fijo + filtros.
class AppListToolbar extends StatelessWidget {
  const AppListToolbar({
    super.key,
    this.count = 0,
    this.countLabel = '',
    this.subtitle,
    this.showCounter = false,
    this.activeFilters = const [],
    this.onClearFilters,
    required this.searchBar,
    this.filterAnchor,
  });

  final int count;
  final String countLabel;
  final String? subtitle;
  final bool showCounter;
  final List<AppActiveFilterChip> activeFilters;
  final VoidCallback? onClearFilters;
  final Widget searchBar;
  final Widget? filterAnchor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactWidth = constraints.maxWidth < 600;
        final stackSearchAndFilter =
            constraints.maxWidth < 260 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.5;

        if (isCompactWidth) {
          if (stackSearchAndFilter) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                searchBar,
                if (filterAnchor != null) ...[
                  const SizedBox(height: AppInsets.sm),
                  Align(alignment: Alignment.centerLeft, child: filterAnchor!),
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: searchBar),
              if (filterAnchor != null) ...[
                const SizedBox(width: AppInsets.sm),
                filterAnchor!,
              ],
            ],
          );
        }

        final searchWidth = constraints.maxWidth >= 900 ? 320.0 : 260.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: activeFilters.isNotEmpty
                  ? _ActiveFiltersStrip(
                      filters: activeFilters,
                      onClearAll: activeFilters.length >= 2
                          ? onClearFilters
                          : null,
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(width: AppInsets.md),
            SizedBox(width: searchWidth, child: searchBar),
            if (filterAnchor != null) ...[
              const SizedBox(width: AppInsets.sm),
              filterAnchor!,
            ],
          ],
        );
      },
    );
  }
}

class _ActiveFiltersStrip extends StatefulWidget {
  const _ActiveFiltersStrip({required this.filters, this.onClearAll});

  final List<AppActiveFilterChip> filters;
  final VoidCallback? onClearAll;

  @override
  State<_ActiveFiltersStrip> createState() => _ActiveFiltersStripState();
}

class _ActiveFiltersStripState extends State<_ActiveFiltersStrip> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;
    final delta = event.scrollDelta.dy != 0
        ? event.scrollDelta.dy
        : event.scrollDelta.dx;
    if (delta == 0) return;
    final target = (_controller.offset + delta).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    _controller.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Flexible(
          child: Listener(
            onPointerSignal: _handlePointerSignal,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
                dragDevices: const {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                },
              ),
              child: SingleChildScrollView(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < widget.filters.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppInsets.xs + 2),
                      _FilterChipPill(chip: widget.filters[i]),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (widget.onClearAll != null) ...[
          const SizedBox(width: AppInsets.xs),
          TextButton(
            onPressed: widget.onClearAll,
            style: TextButton.styleFrom(
              foregroundColor: colors.onSurfaceVariant,
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: AppInsets.sm),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Limpiar'),
          ),
        ],
      ],
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({required this.chip});

  final AppActiveFilterChip chip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.primaryContainer.withValues(alpha: 0.65),
      shape: StadiumBorder(
        side: BorderSide(color: colors.primary.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: chip.onRemove,
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppInsets.md,
            right: AppInsets.sm,
            top: 6,
            bottom: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  chip.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppInsets.xs),
              Icon(
                Icons.close_rounded,
                size: 15,
                color: colors.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
