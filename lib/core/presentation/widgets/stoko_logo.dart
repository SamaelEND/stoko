import 'package:material_ui/material_ui.dart';

/// Logo oficial de Stoko generado desde `stoko_logo.svg` con variante
/// automática para tema claro (`#071F44` + `#FE6B01`) y oscuro (`#F1F5F9` + `#FE6B01`).
class StokoLogo extends StatelessWidget {
  const StokoLogo({super.key, this.size = 34});

  final double size;

  static const String lightAsset = 'assets/images/stoko_logo_light.png';
  static const String darkAsset = 'assets/images/stoko_logo_dark.png';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      isDark ? darkAsset : lightAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Logo de Stoko',
    );
  }
}
