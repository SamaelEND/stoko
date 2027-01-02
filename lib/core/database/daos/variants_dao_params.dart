import 'package:equatable/equatable.dart';

/// Parámetros tipados para operaciones del DAO de variantes.
final class CreateVariantAttributeDaoParams extends Equatable {
  const CreateVariantAttributeDaoParams({
    required this.name,
    this.description,
    this.isActive = true,
  });

  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [name, description, isActive];
}

final class UpdateVariantAttributeDaoParams extends Equatable {
  const UpdateVariantAttributeDaoParams({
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

final class CreateVariantAttributeValueDaoParams extends Equatable {
  const CreateVariantAttributeValueDaoParams({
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

final class UpdateVariantAttributeValueDaoParams extends Equatable {
  const UpdateVariantAttributeValueDaoParams({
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

final class ProductVariantDaoItem extends Equatable {
  const ProductVariantDaoItem({
    this.id,
    required this.sku,
    required this.label,
    this.salePriceCents,
    this.isActive = true,
    this.attributeValueIds = const [],
  });

  final String? id;
  final String sku;
  final String label;
  final int? salePriceCents;
  final bool isActive;
  final List<String> attributeValueIds;

  @override
  List<Object?> get props => [
    id,
    sku,
    label,
    salePriceCents,
    isActive,
    attributeValueIds,
  ];
}

final class SaveProductVariantsDaoParams extends Equatable {
  const SaveProductVariantsDaoParams({
    required this.productId,
    required this.trackStockByVariant,
    required this.variants,
    this.optionalAttributeIds = const [],
  });

  final String productId;
  final bool trackStockByVariant;
  final List<ProductVariantDaoItem> variants;
  final List<String> optionalAttributeIds;

  @override
  List<Object?> get props => [
    productId,
    trackStockByVariant,
    variants,
    optionalAttributeIds,
  ];
}
