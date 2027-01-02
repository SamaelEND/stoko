import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/responsive.dart';

/// Centra el contenido principal y limita el ancho útil en pantallas grandes.
class ContentBounds extends StatelessWidget {
  const ContentBounds({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.contentMaxWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.pagePadding;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + horizontal * 2),
        child: Padding(
          padding:
              padding ??
              EdgeInsets.fromLTRB(
                horizontal,
                context.pageTopPadding,
                horizontal,
                0,
              ),
          child: child,
        ),
      ),
    );
  }
}
