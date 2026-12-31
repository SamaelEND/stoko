import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/responsive.dart';

/// Estándar adaptativo de Stoko para vistas de detalle:
/// - En tablet/escritorio (`!isCompact`): panel lateral derecho (Side Sheet).
/// - En móvil (`isCompact`): vista de pantalla completa.
Future<T?> showAppDetailSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double sideSheetWidth = 440,
}) {
  final compact = context.isCompact;
  final barrierLabel = MaterialLocalizations.of(context)
      .modalBarrierDismissLabel;

  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: !compact,
    barrierLabel: barrierLabel,
    barrierColor: compact ? Colors.transparent : Colors.black54,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, _, _) {
      if (compact) {
        return SizedBox.expand(child: builder(dialogContext));
      }
      final theme = Theme.of(dialogContext);
      final colors = theme.colorScheme;
      final surface = theme.cardTheme.color ?? colors.surface;
      final maxWidth = sideSheetWidth.clamp(
        320.0,
        MediaQuery.sizeOf(dialogContext).width * 0.9,
      );

      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            minHeight: double.infinity,
          ),
          child: Material(
            color: surface,
            surfaceTintColor: Colors.transparent,
            elevation: 8,
            shape: Border(left: BorderSide(color: colors.outlineVariant)),
            clipBehavior: Clip.antiAlias,
            child: builder(dialogContext),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      final begin = compact ? const Offset(0, 0.06) : const Offset(1, 0);
      return SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero).animate(curved),
        child: FadeTransition(opacity: curved, child: child),
      );
    },
  );
}

/// Estructura estándar para contenido dentro de [showAppDetailSheet]:
/// - En móvil: `Scaffold` de pantalla completa con `AppBar` y botón atrás.
/// - En escritorio/tablet: cabecera con cierre, cuerpo con scroll y footer fijo.
class AppDetailLayout extends StatelessWidget {
  const AppDetailLayout({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (context.isCompact) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Volver',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppInsets.lg),
                  child: body,
                ),
              ),
              if (footer != null) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppInsets.lg),
                  child: footer!,
                ),
              ],
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppInsets.xl,
              AppInsets.lg,
              AppInsets.sm,
              AppInsets.lg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: AppInsets.xs),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppInsets.xl),
              child: body,
            ),
          ),
          if (footer != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppInsets.lg),
              child: footer!,
            ),
          ],
        ],
      ),
    );
  }
}
