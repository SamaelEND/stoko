import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/responsive.dart';

/// Ancho estándar unificado para todas las cuadrículas de tarjetas en Stoko.
const double kDefaultCardWidth = 260;

/// Cuadrícula adaptable de cards sin librerías externas y sensible a la escala de texto.
/// Mantiene `header` montado en el mismo `ListView.builder` incluso cuando `itemCount == 0`
/// para no perder el foco del buscador ni cerrar popovers de filtros.
class CardGrid extends StatelessWidget {
  const CardGrid({
    super.key,
    required this.itemCount,
    required this.horizontalCard,
    required this.verticalCard,
    this.header,
    this.emptyState,
    this.padding = const EdgeInsets.only(bottom: 88),
    this.cardWidth = kDefaultCardWidth,
  });

  final int itemCount;
  final IndexedWidgetBuilder horizontalCard;
  final IndexedWidgetBuilder verticalCard;
  final Widget? header;
  final Widget? emptyState;
  final EdgeInsetsGeometry padding;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 600 || context.isShort;
        final fixed = !compact && box.maxWidth >= 900;
        final gap = compact ? AppInsets.sm : AppInsets.md;
        final factor = MediaQuery.textScalerOf(context).scale(14) / 14;
        final computedWidth = math.min(
          (compact ? 340.0 : cardWidth) * factor,
          box.maxWidth,
        );
        final columns = math.max(
          1,
          ((box.maxWidth + gap) / (computedWidth + gap)).floor(),
        );
        final builder = compact ? horizontalCard : verticalCard;
        final hasHeader = header != null;
        final showEmpty = itemCount == 0 && emptyState != null;
        final contentCount = showEmpty ? 1 : (itemCount / columns).ceil();

        return ListView.builder(
          padding: padding,
          itemCount: contentCount + (hasHeader ? 1 : 0),
          itemBuilder: (context, index) {
            if (hasHeader && index == 0) {
              return Padding(
                padding: EdgeInsets.only(bottom: compact ? AppInsets.sm : 10),
                child: header!,
              );
            }
            if (showEmpty) {
              return emptyState!;
            }
            final row = hasHeader ? index - 1 : index;

            Widget? card(int col) {
              final i = row * columns + col;
              return i < itemCount ? builder(context, i) : null;
            }

            return Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < columns; col++) ...[
                      if (col > 0) SizedBox(width: gap),
                      if (fixed)
                        SizedBox(width: computedWidth, child: card(col))
                      else
                        Expanded(child: card(col) ?? const SizedBox.shrink()),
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
