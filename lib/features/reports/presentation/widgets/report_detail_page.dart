import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/theme/app_tokens.dart';

/// Fila de detalle (etiqueta + valor) para [ReportDetailPage].
final class ReportDetailEntry {
  const ReportDetailEntry({required this.label, required this.value});

  final String label;
  final String value;
}

/// Pantalla completa reutilizable de detalle de solo lectura con botón de retroceso.
class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({
    super.key,
    required this.title,
    this.subtitle,
    this.highlightLabel,
    this.highlightValue,
    required this.entries,
    this.action,
  });

  final String title;
  final String? subtitle;
  final String? highlightLabel;
  final String? highlightValue;
  final List<ReportDetailEntry> entries;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppInsets.lg),
          children: [
            AppDataListCard(
              footer: (highlightValue != null)
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (highlightLabel != null)
                          Text(
                            highlightLabel!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        Flexible(
                          child: Text(
                            highlightValue!,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: AppInsets.xs),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppInsets.md),
            AppDataListCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppInsets.md,
                vertical: AppInsets.sm,
              ),
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        color: colors.outlineVariant.withValues(alpha: 0.4),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppInsets.sm,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              entries[i].label,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppInsets.md),
                          Expanded(
                            child: Text(
                              entries[i].value,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppInsets.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Abre [ReportDetailPage] a pantalla completa con botón de retroceso nativo.
Future<void> openReportDetailPage(
  BuildContext context, {
  required String title,
  String? subtitle,
  String? highlightLabel,
  String? highlightValue,
  required List<ReportDetailEntry> entries,
  Widget? action,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ReportDetailPage(
        title: title,
        subtitle: subtitle,
        highlightLabel: highlightLabel,
        highlightValue: highlightValue,
        entries: entries,
        action: action,
      ),
    ),
  );
}
