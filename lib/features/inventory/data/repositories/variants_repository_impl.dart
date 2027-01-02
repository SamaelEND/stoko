import 'package:drift/native.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/variants_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/variant_attribute.dart';
import '../../domain/repositories/variants_repository.dart';
import '../models/variant_mappers.dart';

/// Implementación local de [VariantsRepository] respaldada por [VariantsDao].
class VariantsRepositoryImpl implements VariantsRepository {
  VariantsRepositoryImpl(this._dao);

  final VariantsDao _dao;

  @override
  Future<Result<List<VariantAttribute>>> getVariantAttributes({
    bool onlyActive = false,
  }) async {
    try {
      final (attrs, values) = await (
        _dao.getVariantAttributes(onlyActive: onlyActive),
        _dao.getVariantAttributeValues(onlyActive: onlyActive),
      ).wait;
      final valuesByAttr = <String, List<VariantAttributeValueData>>{};
      for (final val in values) {
        valuesByAttr.putIfAbsent(val.attributeId, () => []).add(val);
      }
      return Success(
        attrs
            .map(
              (a) => VariantMappers.attributeFromData(
                a,
                valueRows: valuesByAttr[a.id] ?? const [],
              ),
            )
            .toList(growable: false),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<VariantAttribute>> createVariantAttribute(
    CreateVariantAttributeParams params,
  ) async {
    try {
      final existing = await _dao.getVariantAttributes();
      final target = params.name.trim().toLowerCase();
      if (existing.any((a) => a.name.trim().toLowerCase() == target)) {
        return const FailureResult(
          ValidationFailure(
            'Ya existe un atributo de variante con ese nombre.',
          ),
        );
      }
      final created = await _dao.insertVariantAttribute(
        CreateVariantAttributeDaoParams(
          name: params.name,
          description: params.description,
          isActive: params.isActive,
        ),
      );
      final createdValues = <VariantAttributeValueData>[];
      for (final valueName in params.initialValues) {
        final v = await _dao.insertVariantAttributeValue(
          CreateVariantAttributeValueDaoParams(
            attributeId: created.id,
            name: valueName,
          ),
        );
        createdValues.add(v);
      }
      return Success(
        VariantMappers.attributeFromData(created, valueRows: createdValues),
      );
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          uniqueMessage: 'Ya existe un atributo de variante con ese nombre.',
        ),
      );
    }
  }

  static const String _systemRecordError =
      'Este registro es del sistema y no se puede editar; solo puedes desactivarlo.';

  @override
  Future<Result<VariantAttribute>> updateVariantAttribute(
    UpdateVariantAttributeParams params,
  ) async {
    try {
      final current = await _dao.getVariantAttributeById(params.id);
      if (current == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el atributo de variante.'),
        );
      }
      if (current.isSystem &&
          (current.name != params.name ||
              current.description != params.description)) {
        return const FailureResult(ValidationFailure(_systemRecordError));
      }
      final existing = await _dao.getVariantAttributes();
      final target = params.name.trim().toLowerCase();
      if (existing.any(
        (a) => a.id != params.id && a.name.trim().toLowerCase() == target,
      )) {
        return const FailureResult(
          ValidationFailure(
            'Ya existe un atributo de variante con ese nombre.',
          ),
        );
      }
      final updated = await _dao.updateVariantAttribute(
        UpdateVariantAttributeDaoParams(
          id: params.id,
          name: params.name,
          description: params.description,
          isActive: params.isActive,
        ),
      );
      if (updated == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el atributo de variante.'),
        );
      }
      final values = await _dao.getVariantAttributeValues(
        attributeId: updated.id,
      );
      return Success(
        VariantMappers.attributeFromData(updated, valueRows: values),
      );
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          uniqueMessage: 'Ya existe un atributo de variante con ese nombre.',
        ),
      );
    }
  }

  @override
  Future<Result<VariantAttributeValue>> createVariantAttributeValue(
    CreateVariantAttributeValueParams params,
  ) async {
    try {
      final existing = await _dao.getVariantAttributeValues(
        attributeId: params.attributeId,
      );
      final target = params.name.trim().toLowerCase();
      if (existing.any((v) => v.name.trim().toLowerCase() == target)) {
        return const FailureResult(
          ValidationFailure('Ese valor ya existe en este atributo.'),
        );
      }
      final created = await _dao.insertVariantAttributeValue(
        CreateVariantAttributeValueDaoParams(
          attributeId: params.attributeId,
          name: params.name,
          isActive: params.isActive,
        ),
      );
      final attr = await _dao.getVariantAttributeById(params.attributeId);
      return Success(
        VariantMappers.valueFromData(created, attributeName: attr?.name ?? ''),
      );
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          uniqueMessage: 'Ese valor ya existe en este atributo.',
        ),
      );
    }
  }

  @override
  Future<Result<({int variantCount, int productCount})>>
  getVariantAttributeValueUsage(String valueId) async {
    try {
      return Success(await _dao.getVariantAttributeValueUsage(valueId));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<VariantAttributeValue>> updateVariantAttributeValue(
    UpdateVariantAttributeValueParams params,
  ) async {
    try {
      final current = await _dao.getVariantAttributeValueById(params.id);
      if (current == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el valor de variante.'),
        );
      }
      if (current.isSystem && current.name != params.name) {
        return const FailureResult(ValidationFailure(_systemRecordError));
      }
      final existing = await _dao.getVariantAttributeValues(
        attributeId: current.attributeId,
      );
      final target = params.name.trim().toLowerCase();
      if (existing.any(
        (v) => v.id != params.id && v.name.trim().toLowerCase() == target,
      )) {
        return const FailureResult(
          ValidationFailure('Ese valor ya existe en este atributo.'),
        );
      }
      final updated = await _dao.updateVariantAttributeValue(
        UpdateVariantAttributeValueDaoParams(
          id: params.id,
          name: params.name,
          isActive: params.isActive,
        ),
      );
      if (updated == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el valor de variante.'),
        );
      }
      final attr = await _dao.getVariantAttributeById(updated.attributeId);
      return Success(
        VariantMappers.valueFromData(updated, attributeName: attr?.name ?? ''),
      );
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          uniqueMessage: 'Ese valor ya existe en este atributo.',
        ),
      );
    }
  }

  @override
  Future<Result<List<String>>> getAllVariantSkus() async {
    try {
      return Success(await _dao.getAllVariantSkus());
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<ProductVariant>>> saveProductVariants(
    SaveProductVariantsParams params,
  ) async {
    try {
      await _dao.saveProductVariants(
        VariantMappers.toSaveProductVariantsDaoParams(params),
      );
      final variants = await VariantMappers.loadVariantsForProduct(
        _dao,
        params.productId,
      );
      return Success(variants);
    } catch (error) {
      return FailureResult(
        _mapError(
          error,
          uniqueMessage: 'Ya existe otra variante con ese mismo SKU.',
        ),
      );
    }
  }

  @override
  Future<Result<void>> setTrackStockByVariant({
    required String productId,
    required bool enabled,
  }) async {
    try {
      await _dao.setTrackStockByVariant(productId: productId, enabled: enabled);
      return const Success(null);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  Failure _mapError(
    Object error, {
    String uniqueMessage = 'Ya existe un registro con ese valor.',
  }) {
    if (error is ArgumentError) {
      return ValidationFailure(error.message?.toString() ?? 'Datos inválidos.');
    }
    if (error is SqliteException) {
      final upper = error.message.toUpperCase();
      if (upper.contains('UNIQUE')) {
        return ValidationFailure(uniqueMessage);
      }
      if (upper.contains('FOREIGN KEY')) {
        return const ValidationFailure('La referencia seleccionada no existe.');
      }
      return DatabaseFailure('Error de base de datos: ${error.message}');
    }
    return UnexpectedFailure('Ocurrió un error inesperado: $error');
  }
}
