import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/value_objects/quantity.dart';
import 'sales_product_card.dart';

/// Cuadrícula adaptable de tarjetas vendibles (2 columnas en móvil, más en
/// tablet/escritorio) con altura flexible por fila para evitar desbordes.
class SalesProductGrid extends StatelessWidget {
  const SalesProductGrid({
    super.key,
    required this.entries,
    required this.cartQuantityFor,
    required this.onAddPressed,
    this.header,
    this.padding = const EdgeInsets.fromLTRB(
      AppInsets.lg,
      0,
      AppInsets.lg,
      AppInsets.xl,
    ),
  });

  final Widget? header;
  final List<SellableEntry> entries;
  final Quantity? Function(SellableEntry entry) cartQuantityFor;
  final ValueChanged<SellableEntry> onAddPressed;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600 || context.isShort;
        final gap = compact ? AppInsets.sm : AppInsets.lg;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final factor = textScale.clamp(1.0, 1.8);
        final minCardWidth = (compact ? 155.0 : 210.0) * factor;
        final columns = math.max(
          1,
          ((constraints.maxWidth + gap) / (minCardWidth + gap)).floor(),
        );
        final rows = (entries.length / columns).ceil();
        final hasHeader = header != null;

        return ListView.builder(
          padding: padding,
          itemCount: rows + (hasHeader ? 1 : 0),
          itemBuilder: (context, index) {
            if (hasHeader && index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppInsets.md),
                child: header!,
              );
            }
            final row = hasHeader ? index - 1 : index;
            Widget buildCard(int col) {
              final entryIndex = row * columns + col;
              if (entryIndex >= entries.length) return const SizedBox.shrink();
              final entry = entries[entryIndex];
              return SalesProductCard(
                key: ValueKey<String>(entry.cardKey),
                entry: entry,
                inCartQuantity: cartQuantityFor(entry),
                onAddPressed: () => onAddPressed(entry),
              );
            }

            return Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < columns; col++) ...[
                      if (col > 0) SizedBox(width: gap),
                      Expanded(child: buildCard(col)),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
