import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/extensions/notification_utils.dart';
import '../../utils/responsive.dart';
import 'mobile_shell_drawer.dart';
import 'service_point_switcher_pill.dart';

/// Cabecera de sección con breadcrumb sutil, título principal,
/// pastilla verde para cambiar de Punto de Servicio y botones de acción.
class AppPageHeader extends StatefulWidget {
  const AppPageHeader({
    super.key,
    required this.sectionLabel,
    required this.title,
    this.subtitle,
    this.titleBadges = const [],
    this.actions = const [],
    this.trailing,
    this.showServicePointPill = false,
    this.selectedServicePointId,
    this.onServicePointSelected,
    this.onManageServicePoints,
  });

  final String sectionLabel;
  final String title;
  final String? subtitle;
  final List<Widget> titleBadges;
  final List<Widget> actions;
  final Widget? trailing;
  final bool showServicePointPill;
  final String? selectedServicePointId;
  final ValueChanged<String>? onServicePointSelected;
  final VoidCallback? onManageServicePoints;

  @override
  State<AppPageHeader> createState() => _AppPageHeaderState();
}

class _AppPageHeaderState extends State<AppPageHeader> {
  @override
  void initState() {
    super.initState();
    NotificationHeaderRegistry.register(context);
  }

  @override
  void dispose() {
    NotificationHeaderRegistry.unregister(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.35;
          final compact =
              constraints.maxWidth < 680 || isLargeText || context.isShort;
          final horizontalPad = compact ? AppInsets.md : AppInsets.lg;
          final verticalPad = compact ? AppInsets.sm : 10.0;

          final hasDrawer = MobileShellDrawerScope.maybeOf(context) != null;
          final titleBlock = Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (hasDrawer) ...[
                const MobileDrawerButton(),
                const SizedBox(width: AppInsets.xs),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!compact) ...[
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${widget.sectionLabel} › ',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            TextSpan(
                              text: widget.title,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppInsets.xs),
                    ],
                    Wrap(
                      spacing: AppInsets.sm,
                      runSpacing: AppInsets.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          widget.title,
                          style:
                              (compact
                                      ? theme.textTheme.titleMedium
                                      : theme.textTheme.titleLarge)
                                  ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (widget.showServicePointPill)
                          ServicePointSwitcherPill(
                            selectedPointId: widget.selectedServicePointId,
                            onSelected: widget.onServicePointSelected,
                            onManagePoints: widget.onManageServicePoints,
                          ),
                        ...widget.titleBadges,
                      ],
                    ),
                    if (widget.subtitle != null &&
                        widget.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        widget.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.trailing != null) ...[
                const SizedBox(width: AppInsets.xs),
                widget.trailing!,
              ],
            ],
          );

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: verticalPad,
            ),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      titleBlock,
                      if (widget.actions.isNotEmpty) ...[
                        const SizedBox(height: AppInsets.md),
                        Wrap(
                          spacing: AppInsets.sm,
                          runSpacing: AppInsets.sm,
                          children: widget.actions,
                        ),
                      ],
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: titleBlock),
                      if (widget.actions.isNotEmpty) ...[
                        const SizedBox(width: AppInsets.md),
                        Wrap(
                          spacing: AppInsets.sm,
                          runSpacing: AppInsets.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: widget.actions,
                        ),
                      ],
                    ],
                  ),
          );
        },
      ),
    );
  }
}
