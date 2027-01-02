import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import 'app_pressable.dart';

/// Tarjeta reutilizable de lista para móvil y escritorio:
/// - Sin [footer]: tarjeta compacta para información breve.
/// - Con [footer]: agrega un divisor sutil y una sección inferior para métricas o acciones.
class AppDataListCard extends StatelessWidget {
  const AppDataListCard({
    super.key,
    required this.child,
    this.footer,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppInsets.md,
      vertical: 10,
    ),
    this.footerPadding = const EdgeInsets.symmetric(
      horizontal: AppInsets.md,
      vertical: AppInsets.sm,
    ),
    this.minHeight,
    this.onTap,
  });

  final Widget child;
  final Widget? footer;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry footerPadding;
  final double? minHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight ?? 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: padding, child: child),
          if (footer != null) ...[
            Divider(
              height: 1,
              thickness: 1,
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
            Padding(padding: footerPadding, child: footer),
          ],
        ],
      ),
    );

    final card = Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: onTap != null ? InkWell(onTap: onTap, child: content) : content,
    );

    return onTap != null ? AppPressable(child: card) : card;
  }
}
