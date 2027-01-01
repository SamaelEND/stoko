import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

/// Barra de herramientas de lista estándar de Stoko:
/// - En pantallas amplias (>= 600 dp): píldora de conteo a la izquierda y búsqueda + filtros a la derecha.
/// - En móvil (< 600 dp): conteo arriba y fila completa de búsqueda + filtros debajo.
class AppListToolbar extends StatelessWidget {
  const AppListToolbar({
    super.key,
    required this.count,
    required this.countLabel,
    this.subtitle,
    this.showCounter = true,
    required this.searchBar,
    this.filterAnchor,
  });

  final int count;
  final String countLabel;
  final String? subtitle;
  final bool showCounter;
  final Widget searchBar;
  final Widget? filterAnchor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final counterWidget = Wrap(
      spacing: AppInsets.sm,
      runSpacing: AppInsets.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppInsets.md,
            vertical: AppInsets.xs,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$count ',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(
                  text: countLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty)
          Text(
            '· $subtitle',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        if (compact) {
          final stackSearchAndFilter =
              constraints.maxWidth < 360 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.35;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showCounter) ...[
                counterWidget,
                const SizedBox(height: AppInsets.sm),
              ],
              if (stackSearchAndFilter) ...[
                searchBar,
                if (filterAnchor != null) ...[
                  const SizedBox(height: AppInsets.sm),
                  Align(alignment: Alignment.centerLeft, child: filterAnchor!),
                ],
              ] else
                Row(
                  children: [
                    Expanded(child: searchBar),
                    if (filterAnchor != null) ...[
                      const SizedBox(width: AppInsets.sm),
                      filterAnchor!,
                    ],
                  ],
                ),
            ],
          );
        }

        final searchWidth = constraints.maxWidth >= 900 ? 300.0 : 230.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: counterWidget),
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
