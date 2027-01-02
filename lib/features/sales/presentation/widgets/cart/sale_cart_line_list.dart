import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/sale_cart_line.dart';
import 'sale_cart_line_tile.dart';

/// Lista de tarjetas individuales del carrito separadas por un espacio uniforme.
class SaleCartLineList extends StatelessWidget {
  const SaleCartLineList({
    super.key,
    required this.lines,
    required this.enabled,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final List<SaleCartLine> lines;
  final bool enabled;
  final ValueChanged<String> onIncrement;
  final ValueChanged<String> onDecrement;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < lines.length; index++) ...[
          if (index > 0) const SizedBox(height: AppInsets.sm),
          SaleCartLineTile(
            key: ValueKey<String>(lines[index].lineKey),
            line: lines[index],
            enabled: enabled,
            onIncrement: () => onIncrement(lines[index].lineKey),
            onDecrement: () => onDecrement(lines[index].lineKey),
            onRemove: () => onRemove(lines[index].lineKey),
          ),
        ],
      ],
    );
  }
}
