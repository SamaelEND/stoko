import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/value_objects/money.dart';
import '../../../domain/entities/sale_cart_line.dart';
import 'sale_add_to_cart_controls.dart';

/// Layout de escritorio/tablet en 2 columnas con footer dedicado abajo.
class SaleDesktopTwoColumnDialog extends StatelessWidget {
  const SaleDesktopTwoColumnDialog({
    super.key,
    required this.pillText,
    required this.productName,
    required this.allowDecimals,
    required this.hasVariants,
    required this.productHeader,
    this.variantCarousel,
    this.optionalBox,
    required this.quantityControl,
    this.noticeWidget,
    required this.productCartLines,
    required this.summaryLabel,
    required this.subtotal,
    required this.canAdd,
    this.secondaryLabel,
    required this.primaryLabel,
    required this.onRemoveLine,
    required this.onAddAndKeep,
    required this.onPrimaryPressed,
  });

  final String pillText;
  final String productName;
  final bool allowDecimals;
  final bool hasVariants;
  final Widget productHeader;
  final Widget? variantCarousel;
  final Widget? optionalBox;
  final Widget quantityControl;
  final Widget? noticeWidget;
  final List<SaleCartLine> productCartLines;
  final String summaryLabel;
  final Money? subtotal;
  final bool canAdd;
  final String? secondaryLabel;
  final String primaryLabel;
  final ValueChanged<String> onRemoveLine;
  final VoidCallback onAddAndKeep;
  final VoidCallback? onPrimaryPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxH = (MediaQuery.sizeOf(context).height * 0.88).clamp(440.0, 720.0);

    return Dialog(
      insetPadding: const EdgeInsets.all(AppInsets.xl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.dialog),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 920,
          minHeight: 420,
          maxHeight: maxH,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppInsets.xl,
                AppInsets.md,
                AppInsets.md,
                AppInsets.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppInsets.sm,
                      runSpacing: AppInsets.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Agregar al carrito',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (pillText.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppInsets.sm,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: Text(
                              pillText,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppInsets.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          productHeader,
                          if (variantCarousel != null) ...[
                            const SizedBox(height: AppInsets.lg),
                            variantCarousel!,
                          ],
                          if (optionalBox != null) ...[
                            const SizedBox(height: AppInsets.lg),
                            optionalBox!,
                          ],
                          const SizedBox(height: AppInsets.lg),
                          quantityControl,
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: colors.outlineVariant),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppInsets.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (productCartLines.isNotEmpty) ...[
                              SaleProductCartChips(
                                productName: productName,
                                lines: productCartLines,
                                allowDecimals: allowDecimals,
                                horizontalScroll: true,
                                onRemoveLine: onRemoveLine,
                              ),
                              const SizedBox(height: AppInsets.md),
                            ],
                            SaleSelectionSummaryCard(
                              summaryLabel: summaryLabel,
                              subtotal: subtotal,
                            ),
                            if (noticeWidget != null) ...[
                              const SizedBox(height: AppInsets.md),
                              noticeWidget!,
                            ],
                            if (hasVariants) ...[
                              const SizedBox(height: AppInsets.lg),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                onPressed: canAdd ? onAddAndKeep : null,
                                icon: const Icon(
                                  Icons.add_shopping_cart_rounded,
                                  size: 18,
                                ),
                                label: const Text('Agregar y seguir eligiendo'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppInsets.xl,
                vertical: AppInsets.md,
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppInsets.sm,
                runSpacing: AppInsets.sm,
                children: [
                  if (secondaryLabel != null)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(120, 48),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(secondaryLabel!),
                    ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(180, 48),
                    ),
                    onPressed: onPrimaryPressed,
                    child: Text(primaryLabel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Layout móvil en bottom sheet sin botones de cierre redundantes y con footer fijo.
class SaleMobileAddToCartSheet extends StatelessWidget {
  const SaleMobileAddToCartSheet({
    super.key,
    required this.productName,
    required this.unit,
    required this.allowDecimals,
    required this.hasVariants,
    required this.productHeader,
    this.variantCarousel,
    this.optionalBox,
    this.noticeWidget,
    required this.productCartLines,
    required this.subtotal,
    required this.quantityController,
    required this.canAdd,
    required this.primaryLabel,
    required this.onRemoveLine,
    required this.onStep,
    required this.onQuantityChanged,
    required this.onAddAndKeep,
    required this.onPrimaryPressed,
  });

  final String productName;
  final String unit;
  final bool allowDecimals;
  final bool hasVariants;
  final Widget productHeader;
  final Widget? variantCarousel;
  final Widget? optionalBox;
  final Widget? noticeWidget;
  final List<SaleCartLine> productCartLines;
  final Money? subtotal;
  final TextEditingController quantityController;
  final bool canAdd;
  final String primaryLabel;
  final ValueChanged<String> onRemoveLine;
  final ValueChanged<int> onStep;
  final ValueChanged<String> onQuantityChanged;
  final VoidCallback onAddAndKeep;
  final VoidCallback? onPrimaryPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxHeight = screenHeight * 0.92;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    // En texto muy grande o pantallas muy bajas, desplazar cuerpo + footer juntos evita desborde.
    final pinFooter = textScale <= 1.35 && screenHeight >= 520;

    final bodyChildren = <Widget>[
      productHeader,
      if (variantCarousel != null) ...[
        const SizedBox(height: AppInsets.md),
        variantCarousel!,
      ],
      if (optionalBox != null) ...[
        const SizedBox(height: AppInsets.md),
        optionalBox!,
      ],
      if (noticeWidget != null) ...[
        const SizedBox(height: AppInsets.md),
        noticeWidget!,
      ],
    ];

    final footerContent = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppInsets.lg,
        AppInsets.sm,
        AppInsets.lg,
        AppInsets.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (productCartLines.isNotEmpty) ...[
            SaleProductCartChips(
              productName: productName,
              lines: productCartLines,
              allowDecimals: allowDecimals,
              horizontalScroll: true,
              onRemoveLine: onRemoveLine,
            ),
            const SizedBox(height: AppInsets.sm),
          ],
          SaleQuantityControlRow(
            unit: unit,
            allowDecimals: allowDecimals,
            controller: quantityController,
            subtitle: subtotal != null
                ? 'Subtotal: ${Formatters.formatMoney(subtotal!)}'
                : 'Elige una variante',
            subtitleColor: subtotal != null ? colors.primary : null,
            onStep: onStep,
            onChanged: onQuantityChanged,
            onSubmitted: () => onPrimaryPressed?.call(),
          ),
          if (hasVariants) ...[
            const SizedBox(height: AppInsets.sm),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: canAdd ? onAddAndKeep : null,
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
              label: const Text('Agregar y seguir eligiendo'),
            ),
          ],
          const SizedBox(height: AppInsets.sm),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: onPrimaryPressed,
            child: Text(primaryLabel),
          ),
        ],
      ),
    );

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppInsets.lg,
                  AppInsets.sm,
                  AppInsets.lg,
                  AppInsets.xs,
                ),
                child: Text(
                  'Agregar al carrito',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (pinFooter) ...[
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppInsets.lg,
                      AppInsets.xs,
                      AppInsets.lg,
                      AppInsets.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: bodyChildren,
                    ),
                  ),
                ),
                const Divider(height: 1),
                footerContent,
              ] else
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppInsets.lg,
                            AppInsets.xs,
                            AppInsets.lg,
                            AppInsets.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: bodyChildren,
                          ),
                        ),
                        const Divider(height: 1),
                        footerContent,
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
