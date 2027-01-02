import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/service_points/domain/entities/service_point.dart';
import '../../../features/service_points/presentation/cubit/service_points_cubit.dart';
import '../../../features/service_points/presentation/cubit/service_points_state.dart';
import '../../theme/app_custom_colors.dart';
import '../../theme/app_tokens.dart';

/// Pastilla verde compacta de Punto de Servicio.
/// - Con [onSelected]: abre un menú desplegable para cambiar el punto **solo en la vista actual**.
/// - Sin [onSelected] (`null`): modo informativo de solo lectura (sin interacción).
class ServicePointSwitcherPill extends StatelessWidget {
  const ServicePointSwitcherPill({
    super.key,
    this.selectedPointId,
    this.onSelected,
    this.onManagePoints,
  });

  /// Punto resaltado en la vista actual; si es `null`, refleja el `activePointId` global.
  final String? selectedPointId;

  /// Callback opcional para aplicar el cambio localmente sin alterar el punto global.
  /// Si es `null`, la pastilla se renderiza en modo solo lectura.
  final ValueChanged<String>? onSelected;

  final VoidCallback? onManagePoints;

  @override
  Widget build(BuildContext context) {
    final cubit = _tryReadServicePointsCubit(context);
    if (cubit == null) return const SizedBox.shrink();

    return BlocBuilder<ServicePointsCubit, ServicePointsState>(
      bloc: cubit,
      builder: (context, state) {
        final points = state.servicePoints;
        final effectiveId = selectedPointId ?? state.activePointId;
        final activePoint = _resolvePoint(points, effectiveId);
        final custom = context.customColors;
        final colors = Theme.of(context).colorScheme;
        final theme = Theme.of(context);

        final isActive = activePoint?.isActive ?? false;
        final accent = activePoint == null
            ? colors.onSurfaceVariant
            : (isActive ? custom.feedbackSuccess : custom.feedbackWarning);
        final bgColor = activePoint == null
            ? colors.surfaceContainerHighest.withValues(alpha: 0.6)
            : accent.withValues(alpha: 0.12);
        final borderColor = activePoint == null
            ? colors.outlineVariant
            : accent.withValues(alpha: 0.38);

        final label = activePoint == null
            ? 'Sin punto activo'
            : (isActive ? activePoint.name : '${activePoint.name} (Cerrado)');

        final canOpen =
            onSelected != null && (points.isNotEmpty || onManagePoints != null);

        final pillChild = Material(
          color: bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppInsets.sm + 2,
                vertical: AppInsets.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.storefront_outlined, size: 15, color: accent),
                  const SizedBox(width: AppInsets.xs),
                  Flexible(
                    child: Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (canOpen) ...[
                    const SizedBox(width: 2),
                    Icon(Icons.unfold_more_rounded, size: 15, color: accent),
                  ],
                ],
              ),
            ),
          ),
        );

        if (!canOpen) return pillChild;

        return PopupMenuButton<String>(
          tooltip: 'Cambiar punto de servicio activo',
          constraints: const BoxConstraints(minWidth: 220, maxWidth: 300),
          position: PopupMenuPosition.under,
          offset: const Offset(0, AppInsets.xs),
          padding: EdgeInsets.zero,
          color: colors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
            side: BorderSide(color: colors.outlineVariant),
          ),
          onSelected: (value) {
            if (value == '__manage__') {
              onManagePoints?.call();
              return;
            }
            onSelected?.call(value);
          },
          itemBuilder: (menuContext) => [
            PopupMenuItem<String>(
              enabled: false,
              height: 28,
              child: Text(
                'PUNTOS DE SERVICIO',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            for (final point in points)
              PopupMenuItem<String>(
                value: point.id,
                child: Row(
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 20,
                      color: point.isActive
                          ? custom.feedbackSuccess
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppInsets.sm),
                    Expanded(
                      child: Text(
                        point.isActive ? point.name : '${point.name} (Cerrado)',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: point.id == activePoint?.id
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: point.id == activePoint?.id
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (point.id == activePoint?.id) ...[
                      const SizedBox(width: AppInsets.sm),
                      Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                    ],
                  ],
                ),
              ),
            if (onManagePoints != null) ...[
              const PopupMenuDivider(height: 12),
              PopupMenuItem<String>(
                value: '__manage__',
                child: Row(
                  children: [
                    Icon(Icons.tune_rounded, size: 18, color: colors.primary),
                    const SizedBox(width: AppInsets.sm),
                    Expanded(
                      child: Text(
                        'Gestionar puntos de servicio',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          child: pillChild,
        );
      },
    );
  }

  ServicePoint? _resolvePoint(List<ServicePoint> points, String? id) {
    if (points.isEmpty) return null;
    if (id != null) {
      for (final point in points) {
        if (point.id == id) return point;
      }
    }
    return points.first;
  }

  ServicePointsCubit? _tryReadServicePointsCubit(BuildContext context) {
    try {
      return context.read<ServicePointsCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}
