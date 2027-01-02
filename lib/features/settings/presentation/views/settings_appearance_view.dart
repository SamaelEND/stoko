import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/responsive.dart';

/// Sub-vista de Apariencia (selector de tema claro / oscuro).
class SettingsAppearanceView extends StatelessWidget {
  const SettingsAppearanceView({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final compact = context.isCompact;

    return Column(
      children: [
        if (showHeader)
          const AppPageHeader(
            sectionLabel: 'Configuración',
            title: 'Apariencia',
            showServicePointPill: false,
          ),
        Expanded(
          child: ContentBounds(
            child: ListView(
              children: [
                AppDataListCard(
                  padding: const EdgeInsets.all(AppInsets.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tema de la aplicación',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        'Elige entre modo claro u oscuro para toda la interfaz.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppInsets.md),
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: appThemeMode,
                        builder: (context, mode, _) {
                          final effectiveMode =
                              mode == ThemeMode.dark || mode == ThemeMode.light
                              ? mode
                              : (Theme.of(context).brightness == Brightness.dark
                                    ? ThemeMode.dark
                                    : ThemeMode.light);
                          return SizedBox(
                            width: compact ? double.infinity : null,
                            child: SegmentedButton<ThemeMode>(
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light,
                                  icon: Icon(Icons.light_mode_outlined),
                                  label: Text('Claro'),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark,
                                  icon: Icon(Icons.dark_mode_outlined),
                                  label: Text('Oscuro'),
                                ),
                              ],
                              selected: {effectiveMode},
                              onSelectionChanged: (selection) {
                                if (selection.isNotEmpty) {
                                  setAppThemeMode(selection.first);
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
