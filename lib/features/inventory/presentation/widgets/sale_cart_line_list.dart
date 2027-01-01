import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/sale_cart_line.dart';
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
  final ValueChanged<int> onIncrement;
  final ValueChanged<int> onDecrement;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < lines.length; index++) ...[
          if (index > 0) const SizedBox(height: AppInsets.sm),
          SaleCartLineTile(
            key: ValueKey<int>(lines[index].product.id),
            line: lines[index],
            enabled: enabled,
            onIncrement: () => onIncrement(lines[index].product.id),
            onDecrement: () => onDecrement(lines[index].product.id),
            onRemove: () => onRemove(lines[index].product.id),
          ),
        ],
      ],
    );
  }
}
