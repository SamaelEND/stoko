import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

/// Acción individual mostrada en un [AppSpeedDialFab].
final class AppSpeedDialAction {
  const AppSpeedDialAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// FAB reutilizable para móvil:
/// - Con 1 acción: botón flotante directo (`FloatingActionButton`).
/// - Con 2 o más acciones: speed-dial que despliega tarjetitas arriba del botón.
class AppSpeedDialFab extends StatefulWidget {
  const AppSpeedDialFab({
    super.key,
    required this.heroTag,
    required this.actions,
    this.isDisabled = false,
    this.openTooltip = 'Acciones rápidas',
    this.closeTooltip = 'Cerrar acciones',
    this.resetKey,
  });

  final String heroTag;
  final List<AppSpeedDialAction> actions;
  final bool isDisabled;
  final String openTooltip;
  final String closeTooltip;
  final Object? resetKey;

  @override
  State<AppSpeedDialFab> createState() => _AppSpeedDialFabState();
}

class _AppSpeedDialFabState extends State<AppSpeedDialFab> {
  bool _isOpen = false;

  @override
  void didUpdateWidget(covariant AppSpeedDialFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.resetKey != widget.resetKey || widget.actions.length <= 1) &&
        _isOpen) {
      _isOpen = false;
    }
  }

  void _runAndClose(VoidCallback action) {
    setState(() => _isOpen = false);
    action();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.actions.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.fab),
    );

    if (widget.actions.length == 1) {
      final action = widget.actions.first;
      return FloatingActionButton(
        heroTag: widget.heroTag,
        tooltip: action.label,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: shape,
        onPressed: widget.isDisabled ? null : action.onTap,
        child: Icon(action.icon),
      );
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 160);

    return TapRegion(
      onTapOutside: (_) {
        if (_isOpen) setState(() => _isOpen = false);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedSwitcher(
            duration: animDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                alignment: Alignment.bottomRight,
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: _isOpen
                ? Column(
                    key: const ValueKey('speed_dial_open'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final action in widget.actions) ...[
                        _SpeedDialCard(
                          icon: action.icon,
                          label: action.label,
                          onTap: widget.isDisabled
                              ? null
                              : () => _runAndClose(action.onTap),
                        ),
                        const SizedBox(height: AppInsets.sm),
                      ],
                    ],
                  )
                : const SizedBox.shrink(key: ValueKey('speed_dial_closed')),
          ),
          FloatingActionButton(
            heroTag: widget.heroTag,
            tooltip: _isOpen ? widget.closeTooltip : widget.openTooltip,
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            shape: shape,
            onPressed: widget.isDisabled
                ? null
                : () => setState(() => _isOpen = !_isOpen),
            child: AnimatedRotation(
              turns: _isOpen ? 0.125 : 0.0,
              duration: animDuration,
              curve: Curves.easeOutCubic,
              child: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedDialCard extends StatelessWidget {
  const _SpeedDialCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      elevation: 3,
      color: colors.surface,
      shadowColor: colors.shadow.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppInsets.lg,
              vertical: AppInsets.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: colors.primary),
                const SizedBox(width: AppInsets.sm),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
