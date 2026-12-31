import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

/// Acción inmutable mostrada dentro de [AppActionPopover].
/// Si [onTap] es `null`, se renderiza como elemento deshabilitado.
class AppPopoverAction {
  const AppPopoverAction({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool isDestructive;
}

/// Menú desplegable de acciones con icono tonal, título y subtítulo opcional,
/// reutilizable en botones de tres puntos y cabeceras.
class AppActionPopover extends StatefulWidget {
  const AppActionPopover({
    super.key,
    this.headerLabel,
    required this.actions,
    required this.triggerBuilder,
  });

  final String? headerLabel;
  final List<AppPopoverAction> actions;
  final Widget Function(BuildContext context, MenuController controller)
  triggerBuilder;

  @override
  State<AppActionPopover> createState() => _AppActionPopoverState();
}

class _AppActionPopoverState extends State<AppActionPopover> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(0, AppInsets.xs),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colorScheme.surface),
        surfaceTintColor: WidgetStatePropertyAll(
          colorScheme.surface.withValues(alpha: 0),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: AppInsets.sm),
        ),
      ),
      menuChildren: [
        if (widget.headerLabel != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppInsets.lg,
              AppInsets.xs,
              AppInsets.lg,
              AppInsets.sm,
            ),
            child: Text(
              widget.headerLabel!.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        for (final action in widget.actions)
          _PopoverActionItem(
            action: action,
            onPressed: action.onTap == null
                ? null
                : () {
                    // Cierra el popover antes de disparar la acción.
                    _controller.close();
                    action.onTap!();
                  },
          ),
      ],
      builder: (context, controller, _) =>
          widget.triggerBuilder(context, controller),
    );
  }
}

class _PopoverActionItem extends StatelessWidget {
  const _PopoverActionItem({required this.action, required this.onPressed});

  final AppPopoverAction action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnabled = onPressed != null;
    final iconBgColor = !isEnabled
        ? colorScheme.surfaceContainerHighest
        : (action.isDestructive
              ? colorScheme.errorContainer
              : colorScheme.primaryContainer);
    final iconFgColor = !isEnabled
        ? colorScheme.onSurfaceVariant
        : (action.isDestructive
              ? colorScheme.onErrorContainer
              : colorScheme.onPrimaryContainer);
    final titleColor = !isEnabled
        ? colorScheme.onSurfaceVariant
        : (action.isDestructive ? colorScheme.error : null);

    return MenuItemButton(
      onPressed: onPressed,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(240, 48)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppInsets.lg,
            vertical: AppInsets.sm,
          ),
        ),
      ),
      leadingIcon: Container(
        padding: const EdgeInsets.all(AppInsets.sm),
        decoration: BoxDecoration(
          color: iconBgColor,
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        child: Icon(action.icon, size: 18, color: iconFgColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            action.title,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
          if (action.subtitle != null)
            Text(
              action.subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
