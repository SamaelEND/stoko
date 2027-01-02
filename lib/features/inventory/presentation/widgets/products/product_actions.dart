import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../domain/entities/package.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/variant_attribute.dart';
import '../../../domain/repositories/catalogs_repository.dart';
import '../../cubit/catalogs_cubit.dart';
import 'product_packages_sheet.dart';
import 'product_sale_price_dialog.dart';
import 'product_variants_sheet.dart';

/// Abre la acción independiente de precio de venta y persiste el resultado.
Future<void> openProductSalePriceAction({
  required BuildContext context,
  required Product product,
}) async {
  final cubit = context.read<CatalogsCubit>();
  final saved = await showProductSalePriceDialog(
    context: context,
    product: product,
    onSave: (salePrice) => cubit.updateProductSalePrice(
      UpdateProductSalePriceParams(id: product.id, salePrice: salePrice),
    ),
  );
  if (saved == true && context.mounted) {
    context.showNotificationSuccess(message: 'Precio de venta actualizado.');
  }
}

/// Abre la acción independiente de presentaciones del producto y guarda el conjunto.
Future<void> openProductPackagesAction({
  required BuildContext context,
  required Product product,
  required List<Package> catalogPackages,
  VoidCallback? onManagePresentations,
}) async {
  final cubit = context.read<CatalogsCubit>();
  final saved = await showProductPackagesSheet(
    context: context,
    product: product,
    catalogPackages: catalogPackages,
    onSave: (packages) => cubit.updateProductPackages(
      UpdateProductPackagesParams(
        productId: product.id,
        allowDecimals: product.allowDecimals,
        packages: packages,
      ),
    ),
    onManagePresentations: onManagePresentations,
  );
  if (saved == true && context.mounted) {
    context.showNotificationSuccess(message: 'Presentaciones actualizadas.');
  }
}

/// Abre la acción independiente de variantes del producto y persiste el conjunto.
Future<void> openProductVariantsAction({
  required BuildContext context,
  required Product product,
  required List<VariantAttribute> catalogAttributes,
  VoidCallback? onManageVariants,
}) async {
  final cubit = context.read<CatalogsCubit>();
  final existingSkus = await cubit.loadVariantSkus();
  if (!context.mounted) return;
  final saved = await showProductVariantsSheet(
    context: context,
    product: product,
    catalogAttributes: catalogAttributes,
    existingVariantSkus: existingSkus,
    onSave: cubit.saveProductVariants,
    onManageVariants: onManageVariants,
  );
  if (saved == true && context.mounted) {
    context.showNotificationSuccess(message: 'Variantes actualizadas.');
  }
}
