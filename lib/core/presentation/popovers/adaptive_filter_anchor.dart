import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/responsive.dart';

/// Botón de filtros adaptativo que comparte el mismo contenido y estado:
/// - En móvil o pantallas bajas (`isShort`): abre un panel inferior modal.
/// - En tablet, escritorio y monitor: abre un popover anclado con [MenuAnchor].
class AdaptiveFilterAnchor extends StatefulWidget {
  const AdaptiveFilterAnchor({
    super.key,
    required this.contentBuilder,
    this.label = 'Filtros',
    this.sheetTitle = 'Filtros',
    this.activeCount = 0,
    this.icon = Icons.filter_list_rounded,
    this.popoverMaxWidth = 360,
    this.popoverMaxHeight = 580,
    this.showDropdownIcon = true,
    this.popoverPadding = EdgeInsets.zero,
  });

  final Widget Function(BuildContext context, VoidCallback close)
  contentBuilder;
  final String label;
  final String sheetTitle;
  final int activeCount;
  final IconData icon;
  final double popoverMaxWidth;
  final double popoverMaxHeight;
  final bool showDropdownIcon;
  final EdgeInsetsGeometry? popoverPadding;

  @override
  State<AdaptiveFilterAnchor> createState() => _AdaptiveFilterAnchorState();
}

class _AdaptiveFilterAnchorState extends State<AdaptiveFilterAnchor> {
  final MenuController _menuController = MenuController();

  void _openBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        void closeSheet() => Navigator.of(sheetContext).pop();
        if (widget.popoverPadding == EdgeInsets.zero) {
          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
              ),
              child: widget.contentBuilder(sheetContext, closeSheet),
            ),
          );
        }

        final theme = Theme.of(sheetContext);
        final colorScheme = theme.colorScheme;
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppInsets.lg,
                  AppInsets.sm,
                  AppInsets.sm,
                  AppInsets.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.sheetTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Cerrar',
                      onPressed: closeSheet,
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  padding:
                      widget.popoverPadding ??
                      const EdgeInsets.all(AppInsets.lg),
                  child: widget.contentBuilder(sheetContext, closeSheet),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTriggerButton(
    BuildContext context, {
    required VoidCallback onPressed,
    required bool showChevron,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasActive = widget.activeCount > 0;
    final tooltipText = hasActive
        ? '${widget.label} (${widget.activeCount} activos)'
        : widget.label;
    final iconOnly = MediaQuery.sizeOf(context).width < 390;

    final button = Tooltip(
      message: tooltipText,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: EdgeInsets.symmetric(
            horizontal: iconOnly ? AppInsets.sm : AppInsets.md,
            vertical: AppInsets.sm,
          ),
          backgroundColor: hasActive ? colorScheme.secondaryContainer : null,
          foregroundColor: hasActive
              ? colorScheme.onSecondaryContainer
              : colorScheme.onSurface,
          side: BorderSide(
            color: hasActive
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
        ),
        child: iconOnly
            ? Icon(widget.icon, size: 20)
            : LayoutBuilder(
                builder: (context, constraints) {
                  final label = Text(
                    widget.label,
                    style: theme.textTheme.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: 18),
                      const SizedBox(width: AppInsets.sm),
                      if (constraints.hasBoundedWidth)
                        Flexible(child: label)
                      else
                        label,
                      if (showChevron) ...[
                        const SizedBox(width: AppInsets.xs),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                      ],
                    ],
                  );
                },
              ),
      ),
    );

    if (!hasActive) return button;

    // Badge circular superpuesto en la esquina superior derecha para que el
    // ancho del botón jamás cambie ni desplace la barra de búsqueda.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          top: -6,
          right: -6,
          child: IgnorePointer(
            child: Container(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: widget.activeCount < 10
                    ? BoxShape.circle
                    : BoxShape.rectangle,
                borderRadius: widget.activeCount < 10
                    ? null
                    : BorderRadius.circular(AppRadii.pill),
                border: Border.all(
                  color: theme.scaffoldBackgroundColor,
                  width: 1.5,
                ),
              ),
              child: Text(
                '${widget.activeCount}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isCompact) {
      return _buildTriggerButton(
        context,
        showChevron: false,
        onPressed: () => _openBottomSheet(context),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final resolvedPadding =
        widget.popoverPadding ?? const EdgeInsets.all(AppInsets.lg);

    return MenuAnchor(
      controller: _menuController,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colorScheme.surface),
        elevation: const WidgetStatePropertyAll(6),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
      ),
      menuChildren: [
        Builder(
          builder: (menuContext) {
            final screenSize = MediaQuery.sizeOf(menuContext);
            final maxAvailableWidth = (screenSize.width - AppInsets.xl).clamp(
              260.0,
              double.infinity,
            );
            final fixedWidth = widget.popoverMaxWidth.clamp(
              260.0,
              maxAvailableWidth,
            );
            final maxHeight = widget.popoverMaxHeight.clamp(
              240.0,
              (screenSize.height * 0.8).clamp(240.0, double.infinity),
            );
            final content = widget.contentBuilder(
              menuContext,
              _menuController.close,
            );
            return ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: fixedWidth,
                maxWidth: fixedWidth,
                maxHeight: maxHeight,
              ),
              child: widget.popoverPadding == EdgeInsets.zero
                  ? content
                  : SingleChildScrollView(
                      primary: false,
                      padding: resolvedPadding,
                      child: content,
                    ),
            );
          },
        ),
      ],
      builder: (context, controller, child) {
        return _buildTriggerButton(
          context,
          showChevron: widget.showDropdownIcon,
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
        );
      },
    );
  }
}
