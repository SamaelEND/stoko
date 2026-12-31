import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/timezone_controller.dart';
import '../../domain/entities/service_point.dart';

/// Tarjeta de punto de servicio con estado, fechas, origen y acciones rápidas.
class ServicePointCard extends StatelessWidget {
  const ServicePointCard({
    super.key,
    required this.servicePoint,
    required this.isSelected,
    required this.isBusy,
    required this.onSelect,
    this.onRename,
    required this.onClose,
    this.originPointName,
  });

  final ServicePoint servicePoint;
  final bool isSelected;
  final bool isBusy;
  final VoidCallback onSelect;
  final VoidCallback? onRename;
  final VoidCallback onClose;
  final String? originPointName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;

    final statusBg = servicePoint.isActive
        ? custom.feedbackSuccessBg
        : colors.surfaceContainerHigh;
    final statusFg = servicePoint.isActive
        ? custom.feedbackSuccess
        : colors.onSurfaceVariant;

    final hasActions = !isSelected || servicePoint.isActive || onRename != null;

    return AppDataListCard(
      minHeight: 84,
      padding: const EdgeInsets.all(AppInsets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  servicePoint.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppInsets.xs),
                Text(
                  'Inicio: ${Formatters.formatDateTime(servicePoint.startDate, timezoneId: servicePoint.timezone)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (servicePoint.endDate != null)
                  Text(
                    'Cierre: ${Formatters.formatDateTime(servicePoint.endDate!, timezoneId: servicePoint.timezone)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                Text(
                  'Zona: ${formatTimezoneLabel(servicePoint.timezone)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppInsets.xs),
                Wrap(
                  spacing: AppInsets.xs,
                  runSpacing: AppInsets.xs,
                  children: [
                    _PointPill(
                      icon: servicePoint.isActive
                          ? Icons.play_circle_outline_rounded
                          : Icons.lock_outline_rounded,
                      label: servicePoint.isActive ? 'Activo' : 'Cerrado',
                      backgroundColor: statusBg,
                      foregroundColor: statusFg,
                    ),
                    if (isSelected)
                      _PointPill(
                        icon: Icons.check_circle_rounded,
                        label: 'En uso',
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                      ),
                    if (originPointName != null)
                      _PointPill(
                        icon: Icons.call_split_rounded,
                        label: 'Desde: $originPointName',
                        backgroundColor: custom.feedbackInfoBg,
                        foregroundColor: custom.feedbackInfo,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (hasActions)
            AppActionPopover(
              headerLabel: 'Acciones',
              actions: [
                if (!isSelected)
                  AppPopoverAction(
                    icon: Icons.swap_horiz_rounded,
                    title: 'Usar punto',
                    onTap: isBusy ? null : onSelect,
                  ),
                if (onRename != null)
                  AppPopoverAction(
                    icon: Icons.edit_outlined,
                    title: 'Editar nombre',
                    onTap: isBusy ? null : onRename,
                  ),
                if (servicePoint.isActive)
                  AppPopoverAction(
                    icon: Icons.lock_outline_rounded,
                    title: 'Cerrar punto',
                    isDestructive: true,
                    onTap: isBusy ? null : onClose,
                  ),
              ],
              triggerBuilder: (context, controller) => IconButton(
                tooltip: 'Más opciones',
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: isBusy
                    ? null
                    : () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
              ),
            ),
        ],
      ),
    );
  }
}

class _PointPill extends StatelessWidget {
  const _PointPill({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.sm,
        vertical: AppInsets.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: AppInsets.xs),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foregroundColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
