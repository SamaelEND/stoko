import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

/// Campo de búsqueda reutilizable de Stoko (altura 48dp,
/// tipografía `bodyMedium` de 14px y botón de limpieza accesible).
class SmartSearchBar extends StatelessWidget {
  const SmartSearchBar({
    super.key,
    required this.controller,
    required this.labelText,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String labelText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fillColor = theme.inputDecorationTheme.fillColor ?? colors.surface;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(AppRadii.field),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(width: AppInsets.md),
          Icon(
            Icons.search_rounded,
            size: 18,
            color: colors.onSurfaceVariant.withValues(alpha: 0.8),
          ),
          const SizedBox(width: AppInsets.sm),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                hintText: labelText,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.75),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppInsets.sm,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Limpiar búsqueda',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.close_rounded, size: 18),
                color: colors.onSurfaceVariant,
                onPressed: () {
                  controller.clear();
                  onChanged('');
                  onClear?.call();
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
