import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../entities/product_variant.dart';
import '../entities/variant_attribute.dart';
import '../repositories/variants_repository.dart';
import '../utils/product_sku_generator.dart';

String? _normalizeDescription(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

class GetVariantAttributesUseCase {
  const GetVariantAttributesUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<List<VariantAttribute>>> call({bool onlyActive = false}) {
    return _repository.getVariantAttributes(onlyActive: onlyActive);
  }
}

class CreateVariantAttributeUseCase {
  const CreateVariantAttributeUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<VariantAttribute>> call(
    CreateVariantAttributeParams params,
  ) async {
    final name = TextNormalizer.toTitleCase(params.name);
    if (name.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre del atributo de variante es obligatorio.'),
      );
    }
    final description = _normalizeDescription(params.description);
    if (description != null && description.length > 120) {
      return const FailureResult(
        ValidationFailure(
          'La descripción no puede superar los 120 caracteres.',
        ),
      );
    }
    final normalizedValues = <String>[];
    final seen = <String>{};
    for (final raw in params.initialValues) {
      final clean = TextNormalizer.toTitleCase(raw);
      if (clean.isEmpty) continue;
      if (seen.add(clean.toLowerCase())) {
        normalizedValues.add(clean);
      }
    }
    return _repository.createVariantAttribute(
      CreateVariantAttributeParams(
        name: name,
        description: description,
        initialValues: normalizedValues,
        isActive: params.isActive,
      ),
    );
  }
}

class UpdateVariantAttributeUseCase {
  const UpdateVariantAttributeUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<VariantAttribute>> call(
    UpdateVariantAttributeParams params,
  ) async {
    final name = TextNormalizer.toTitleCase(params.name);
    if (name.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre del atributo de variante es obligatorio.'),
      );
    }
    final description = _normalizeDescription(params.description);
    if (description != null && description.length > 120) {
      return const FailureResult(
        ValidationFailure(
          'La descripción no puede superar los 120 caracteres.',
        ),
      );
    }
    return _repository.updateVariantAttribute(
      UpdateVariantAttributeParams(
        id: params.id,
        name: name,
        description: description,
        isActive: params.isActive,
      ),
    );
  }
}

class CreateVariantAttributeValueUseCase {
  const CreateVariantAttributeValueUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<VariantAttributeValue>> call(
    CreateVariantAttributeValueParams params,
  ) async {
    final name = TextNormalizer.toTitleCase(params.name);
    if (name.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre del valor es obligatorio.'),
      );
    }
    return _repository.createVariantAttributeValue(
      CreateVariantAttributeValueParams(
        attributeId: params.attributeId,
        name: name,
        isActive: params.isActive,
      ),
    );
  }
}

class GetVariantAttributeValueUsageUseCase {
  const GetVariantAttributeValueUsageUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<({int variantCount, int productCount})>> call(String valueId) {
    return _repository.getVariantAttributeValueUsage(valueId);
  }
}

class UpdateVariantAttributeValueUseCase {
  const UpdateVariantAttributeValueUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<VariantAttributeValue>> call(
    UpdateVariantAttributeValueParams params,
  ) async {
    final name = TextNormalizer.toTitleCase(params.name);
    if (name.isEmpty) {
      return const FailureResult(
        ValidationFailure('El nombre del valor es obligatorio.'),
      );
    }
    return _repository.updateVariantAttributeValue(
      UpdateVariantAttributeValueParams(
        id: params.id,
        name: name,
        isActive: params.isActive,
      ),
    );
  }
}

class GetVariantSkusUseCase {
  const GetVariantSkusUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<List<String>>> call() => _repository.getAllVariantSkus();
}

class SaveProductVariantsUseCase {
  const SaveProductVariantsUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<List<ProductVariant>>> call(
    SaveProductVariantsParams params,
  ) async {
    final normalizedItems = <SaveProductVariantItem>[];
    final seenSkus = <String>{};
    final seenLabels = <String>{};

    for (final item in params.variants) {
      final sku = ProductSkuGenerator.normalize(item.sku);
      if (sku.isEmpty) {
        return const FailureResult(
          ValidationFailure('El SKU de cada variante es obligatorio.'),
        );
      }
      if (!seenSkus.add(sku)) {
        return FailureResult(
          ValidationFailure('El SKU "$sku" está repetido entre las variantes.'),
        );
      }
      final label = TextNormalizer.toTitleCase(item.label);
      if (label.isEmpty) {
        return const FailureResult(
          ValidationFailure('Cada variante debe tener un nombre o etiqueta.'),
        );
      }
      if (!seenLabels.add(label.toLowerCase())) {
        return FailureResult(
          ValidationFailure('La variante "$label" está duplicada.'),
        );
      }
      if (item.salePrice != null && item.salePrice!.isNegative) {
        return const FailureResult(
          ValidationFailure('El precio de venta no puede ser negativo.'),
        );
      }
      normalizedItems.add(
        SaveProductVariantItem(
          id: item.id,
          sku: sku,
          label: label,
          salePrice: item.salePrice,
          isActive: item.isActive,
          attributeValueIds: item.attributeValueIds.toSet().toList(),
        ),
      );
    }

    final effectiveTrackStock =
        normalizedItems.isNotEmpty && params.trackStockByVariant;

    return _repository.saveProductVariants(
      SaveProductVariantsParams(
        productId: params.productId,
        trackStockByVariant: effectiveTrackStock,
        variants: normalizedItems,
        optionalAttributeIds: params.optionalAttributeIds.toSet().toList(),
      ),
    );
  }
}

/// Activa o desactiva el control de existencias por variante de un producto.
class SetProductTrackStockByVariantUseCase {
  const SetProductTrackStockByVariantUseCase(this._repository);

  final VariantsRepository _repository;

  Future<Result<void>> call({
    required String productId,
    required bool enabled,
  }) {
    return _repository.setTrackStockByVariant(
      productId: productId,
      enabled: enabled,
    );
  }
}
