import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../entities/product_variant.dart';
import '../entities/variant_attribute.dart';

final class CreateVariantAttributeParams extends Equatable {
  const CreateVariantAttributeParams({
    required this.name,
    this.description,
    this.initialValues = const [],
    this.isActive = true,
  });

  final String name;
  final String? description;
  final List<String> initialValues;
  final bool isActive;

  @override
  List<Object?> get props => [name, description, initialValues, isActive];
}

final class UpdateVariantAttributeParams extends Equatable {
  const UpdateVariantAttributeParams({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });

  final String id;
  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, description, isActive];
}

final class CreateVariantAttributeValueParams extends Equatable {
  const CreateVariantAttributeValueParams({
    required this.attributeId,
    required this.name,
    this.isActive = true,
  });

  final String attributeId;
  final String name;
  final bool isActive;

  @override
  List<Object?> get props => [attributeId, name, isActive];
}

final class UpdateVariantAttributeValueParams extends Equatable {
  const UpdateVariantAttributeValueParams({
    required this.id,
    required this.name,
    required this.isActive,
  });

  final String id;
  final String name;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, isActive];
}

final class SaveProductVariantItem extends Equatable {
  const SaveProductVariantItem({
    this.id,
    required this.sku,
    required this.label,
    this.salePrice,
    this.isActive = true,
    this.attributeValueIds = const [],
  });

  final String? id;
  final String sku;
  final String label;
  final Money? salePrice;
  final bool isActive;
  final List<String> attributeValueIds;

  @override
  List<Object?> get props => [
    id,
    sku,
    label,
    salePrice,
    isActive,
    attributeValueIds,
  ];
}

final class SaveProductVariantsParams extends Equatable {
  const SaveProductVariantsParams({
    required this.productId,
    required this.trackStockByVariant,
    required this.variants,
    this.optionalAttributeIds = const [],
  });

  final String productId;
  final bool trackStockByVariant;
  final List<SaveProductVariantItem> variants;
  final List<String> optionalAttributeIds;

  @override
  List<Object?> get props => [
    productId,
    trackStockByVariant,
    variants,
    optionalAttributeIds,
  ];
}

/// Contrato del catálogo global de atributos de variante y variantes por producto.
abstract interface class VariantsRepository {
  Future<Result<List<VariantAttribute>>> getVariantAttributes({
    bool onlyActive = false,
  });

  Future<Result<VariantAttribute>> createVariantAttribute(
    CreateVariantAttributeParams params,
  );

  Future<Result<VariantAttribute>> updateVariantAttribute(
    UpdateVariantAttributeParams params,
  );

  Future<Result<VariantAttributeValue>> createVariantAttributeValue(
    CreateVariantAttributeValueParams params,
  );

  Future<Result<({int variantCount, int productCount})>>
  getVariantAttributeValueUsage(String valueId);

  Future<Result<VariantAttributeValue>> updateVariantAttributeValue(
    UpdateVariantAttributeValueParams params,
  );

  Future<Result<List<String>>> getAllVariantSkus();

  Future<Result<List<ProductVariant>>> saveProductVariants(
    SaveProductVariantsParams params,
  );

  Future<Result<void>> setTrackStockByVariant({
    required String productId,
    required bool enabled,
  });
}
