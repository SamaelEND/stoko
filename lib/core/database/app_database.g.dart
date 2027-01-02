// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    description,
    isActive,
    isSystem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryData extends DataClass implements Insertable<CategoryData> {
  final String id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;
  final bool isSystem;
  const CategoryData({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.isActive,
    required this.isSystem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['is_system'] = Variable<bool>(isSystem);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isActive: Value(isActive),
      isSystem: Value(isSystem),
    );
  }

  factory CategoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryData(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'isActive': serializer.toJson<bool>(isActive),
      'isSystem': serializer.toJson<bool>(isSystem),
    };
  }

  CategoryData copyWith({
    String? id,
    String? code,
    String? name,
    Value<String?> description = const Value.absent(),
    bool? isActive,
    bool? isSystem,
  }) => CategoryData(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    isActive: isActive ?? this.isActive,
    isSystem: isSystem ?? this.isSystem,
  );
  CategoryData copyWithCompanion(CategoriesCompanion data) {
    return CategoryData(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryData(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, name, description, isActive, isSystem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryData &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.description == this.description &&
          other.isActive == this.isActive &&
          other.isSystem == this.isSystem);
}

class CategoriesCompanion extends UpdateCompanion<CategoryData> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String?> description;
  final Value<bool> isActive;
  final Value<bool> isSystem;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       name = Value(name);
  static Insertable<CategoryData> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? description,
    Expression<bool>? isActive,
    Expression<bool>? isSystem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (isActive != null) 'is_active': isActive,
      if (isSystem != null) 'is_system': isSystem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String?>? description,
    Value<bool>? isActive,
    Value<bool>? isSystem,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products
    with TableInfo<$ProductsTable, ProductData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUnitMeta = const VerificationMeta(
    'baseUnit',
  );
  @override
  late final GeneratedColumn<String> baseUnit = GeneratedColumn<String>(
    'base_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowDecimalsMeta = const VerificationMeta(
    'allowDecimals',
  );
  @override
  late final GeneratedColumn<bool> allowDecimals = GeneratedColumn<bool>(
    'allow_decimals',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_decimals" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _salePriceCentsMeta = const VerificationMeta(
    'salePriceCents',
  );
  @override
  late final GeneratedColumn<int> salePriceCents = GeneratedColumn<int>(
    'sale_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackStockByVariantMeta =
      const VerificationMeta('trackStockByVariant');
  @override
  late final GeneratedColumn<bool> trackStockByVariant = GeneratedColumn<bool>(
    'track_stock_by_variant',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("track_stock_by_variant" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
    salePriceCents,
    trackStockByVariant,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    } else if (isInserting) {
      context.missing(_skuMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_unit')) {
      context.handle(
        _baseUnitMeta,
        baseUnit.isAcceptableOrUnknown(data['base_unit']!, _baseUnitMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUnitMeta);
    }
    if (data.containsKey('allow_decimals')) {
      context.handle(
        _allowDecimalsMeta,
        allowDecimals.isAcceptableOrUnknown(
          data['allow_decimals']!,
          _allowDecimalsMeta,
        ),
      );
    }
    if (data.containsKey('sale_price_cents')) {
      context.handle(
        _salePriceCentsMeta,
        salePriceCents.isAcceptableOrUnknown(
          data['sale_price_cents']!,
          _salePriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('track_stock_by_variant')) {
      context.handle(
        _trackStockByVariantMeta,
        trackStockByVariant.isAcceptableOrUnknown(
          data['track_stock_by_variant']!,
          _trackStockByVariantMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baseUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_unit'],
      )!,
      allowDecimals: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_decimals'],
      )!,
      salePriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_price_cents'],
      ),
      trackStockByVariant: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}track_stock_by_variant'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class ProductData extends DataClass implements Insertable<ProductData> {
  final String id;
  final String categoryId;
  final String sku;
  final String name;
  final String baseUnit;
  final bool allowDecimals;
  final int? salePriceCents;
  final bool trackStockByVariant;
  final bool isActive;
  const ProductData({
    required this.id,
    required this.categoryId,
    required this.sku,
    required this.name,
    required this.baseUnit,
    required this.allowDecimals,
    this.salePriceCents,
    required this.trackStockByVariant,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['sku'] = Variable<String>(sku);
    map['name'] = Variable<String>(name);
    map['base_unit'] = Variable<String>(baseUnit);
    map['allow_decimals'] = Variable<bool>(allowDecimals);
    if (!nullToAbsent || salePriceCents != null) {
      map['sale_price_cents'] = Variable<int>(salePriceCents);
    }
    map['track_stock_by_variant'] = Variable<bool>(trackStockByVariant);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      sku: Value(sku),
      name: Value(name),
      baseUnit: Value(baseUnit),
      allowDecimals: Value(allowDecimals),
      salePriceCents: salePriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(salePriceCents),
      trackStockByVariant: Value(trackStockByVariant),
      isActive: Value(isActive),
    );
  }

  factory ProductData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductData(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      sku: serializer.fromJson<String>(json['sku']),
      name: serializer.fromJson<String>(json['name']),
      baseUnit: serializer.fromJson<String>(json['baseUnit']),
      allowDecimals: serializer.fromJson<bool>(json['allowDecimals']),
      salePriceCents: serializer.fromJson<int?>(json['salePriceCents']),
      trackStockByVariant: serializer.fromJson<bool>(
        json['trackStockByVariant'],
      ),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'sku': serializer.toJson<String>(sku),
      'name': serializer.toJson<String>(name),
      'baseUnit': serializer.toJson<String>(baseUnit),
      'allowDecimals': serializer.toJson<bool>(allowDecimals),
      'salePriceCents': serializer.toJson<int?>(salePriceCents),
      'trackStockByVariant': serializer.toJson<bool>(trackStockByVariant),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  ProductData copyWith({
    String? id,
    String? categoryId,
    String? sku,
    String? name,
    String? baseUnit,
    bool? allowDecimals,
    Value<int?> salePriceCents = const Value.absent(),
    bool? trackStockByVariant,
    bool? isActive,
  }) => ProductData(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    sku: sku ?? this.sku,
    name: name ?? this.name,
    baseUnit: baseUnit ?? this.baseUnit,
    allowDecimals: allowDecimals ?? this.allowDecimals,
    salePriceCents: salePriceCents.present
        ? salePriceCents.value
        : this.salePriceCents,
    trackStockByVariant: trackStockByVariant ?? this.trackStockByVariant,
    isActive: isActive ?? this.isActive,
  );
  ProductData copyWithCompanion(ProductsCompanion data) {
    return ProductData(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      sku: data.sku.present ? data.sku.value : this.sku,
      name: data.name.present ? data.name.value : this.name,
      baseUnit: data.baseUnit.present ? data.baseUnit.value : this.baseUnit,
      allowDecimals: data.allowDecimals.present
          ? data.allowDecimals.value
          : this.allowDecimals,
      salePriceCents: data.salePriceCents.present
          ? data.salePriceCents.value
          : this.salePriceCents,
      trackStockByVariant: data.trackStockByVariant.present
          ? data.trackStockByVariant.value
          : this.trackStockByVariant,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductData(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('sku: $sku, ')
          ..write('name: $name, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('allowDecimals: $allowDecimals, ')
          ..write('salePriceCents: $salePriceCents, ')
          ..write('trackStockByVariant: $trackStockByVariant, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    sku,
    name,
    baseUnit,
    allowDecimals,
    salePriceCents,
    trackStockByVariant,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductData &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.sku == this.sku &&
          other.name == this.name &&
          other.baseUnit == this.baseUnit &&
          other.allowDecimals == this.allowDecimals &&
          other.salePriceCents == this.salePriceCents &&
          other.trackStockByVariant == this.trackStockByVariant &&
          other.isActive == this.isActive);
}

class ProductsCompanion extends UpdateCompanion<ProductData> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<String> sku;
  final Value<String> name;
  final Value<String> baseUnit;
  final Value<bool> allowDecimals;
  final Value<int?> salePriceCents;
  final Value<bool> trackStockByVariant;
  final Value<bool> isActive;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.sku = const Value.absent(),
    this.name = const Value.absent(),
    this.baseUnit = const Value.absent(),
    this.allowDecimals = const Value.absent(),
    this.salePriceCents = const Value.absent(),
    this.trackStockByVariant = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    this.id = const Value.absent(),
    required String categoryId,
    required String sku,
    required String name,
    required String baseUnit,
    this.allowDecimals = const Value.absent(),
    this.salePriceCents = const Value.absent(),
    this.trackStockByVariant = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : categoryId = Value(categoryId),
       sku = Value(sku),
       name = Value(name),
       baseUnit = Value(baseUnit);
  static Insertable<ProductData> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<String>? sku,
    Expression<String>? name,
    Expression<String>? baseUnit,
    Expression<bool>? allowDecimals,
    Expression<int>? salePriceCents,
    Expression<bool>? trackStockByVariant,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (sku != null) 'sku': sku,
      if (name != null) 'name': name,
      if (baseUnit != null) 'base_unit': baseUnit,
      if (allowDecimals != null) 'allow_decimals': allowDecimals,
      if (salePriceCents != null) 'sale_price_cents': salePriceCents,
      if (trackStockByVariant != null)
        'track_stock_by_variant': trackStockByVariant,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? categoryId,
    Value<String>? sku,
    Value<String>? name,
    Value<String>? baseUnit,
    Value<bool>? allowDecimals,
    Value<int?>? salePriceCents,
    Value<bool>? trackStockByVariant,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      baseUnit: baseUnit ?? this.baseUnit,
      allowDecimals: allowDecimals ?? this.allowDecimals,
      salePriceCents: salePriceCents ?? this.salePriceCents,
      trackStockByVariant: trackStockByVariant ?? this.trackStockByVariant,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseUnit.present) {
      map['base_unit'] = Variable<String>(baseUnit.value);
    }
    if (allowDecimals.present) {
      map['allow_decimals'] = Variable<bool>(allowDecimals.value);
    }
    if (salePriceCents.present) {
      map['sale_price_cents'] = Variable<int>(salePriceCents.value);
    }
    if (trackStockByVariant.present) {
      map['track_stock_by_variant'] = Variable<bool>(trackStockByVariant.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('sku: $sku, ')
          ..write('name: $name, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('allowDecimals: $allowDecimals, ')
          ..write('salePriceCents: $salePriceCents, ')
          ..write('trackStockByVariant: $trackStockByVariant, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PackagesTable extends Packages
    with TableInfo<$PackagesTable, PackageData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PackagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    isActive,
    isSystem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'packages';
  @override
  VerificationContext validateIntegrity(
    Insertable<PackageData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PackageData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PackageData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
    );
  }

  @override
  $PackagesTable createAlias(String alias) {
    return $PackagesTable(attachedDatabase, alias);
  }
}

class PackageData extends DataClass implements Insertable<PackageData> {
  final String id;
  final String name;
  final String? description;
  final bool isActive;
  final bool isSystem;
  const PackageData({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
    required this.isSystem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['is_system'] = Variable<bool>(isSystem);
    return map;
  }

  PackagesCompanion toCompanion(bool nullToAbsent) {
    return PackagesCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isActive: Value(isActive),
      isSystem: Value(isSystem),
    );
  }

  factory PackageData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PackageData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'isActive': serializer.toJson<bool>(isActive),
      'isSystem': serializer.toJson<bool>(isSystem),
    };
  }

  PackageData copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    bool? isActive,
    bool? isSystem,
  }) => PackageData(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    isActive: isActive ?? this.isActive,
    isSystem: isSystem ?? this.isSystem,
  );
  PackageData copyWithCompanion(PackagesCompanion data) {
    return PackageData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PackageData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, isActive, isSystem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PackageData &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.isActive == this.isActive &&
          other.isSystem == this.isSystem);
}

class PackagesCompanion extends UpdateCompanion<PackageData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<bool> isActive;
  final Value<bool> isSystem;
  final Value<int> rowid;
  const PackagesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackagesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<PackageData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<bool>? isActive,
    Expression<bool>? isSystem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (isActive != null) 'is_active': isActive,
      if (isSystem != null) 'is_system': isSystem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PackagesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<bool>? isActive,
    Value<bool>? isSystem,
    Value<int>? rowid,
  }) {
    return PackagesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PackagesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductPackagesTable extends ProductPackages
    with TableInfo<$ProductPackagesTable, ProductPackageData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductPackagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  @override
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES packages (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _quantityPerPackageThousandthsMeta =
      const VerificationMeta('quantityPerPackageThousandths');
  @override
  late final GeneratedColumn<int> quantityPerPackageThousandths =
      GeneratedColumn<int>(
        'quantity_per_package_thousandths',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    packageId,
    quantityPerPackageThousandths,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_packages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductPackageData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packageIdMeta);
    }
    if (data.containsKey('quantity_per_package_thousandths')) {
      context.handle(
        _quantityPerPackageThousandthsMeta,
        quantityPerPackageThousandths.isAcceptableOrUnknown(
          data['quantity_per_package_thousandths']!,
          _quantityPerPackageThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityPerPackageThousandthsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productId, packageId, quantityPerPackageThousandths},
  ];
  @override
  ProductPackageData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductPackageData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      )!,
      quantityPerPackageThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_per_package_thousandths'],
      )!,
    );
  }

  @override
  $ProductPackagesTable createAlias(String alias) {
    return $ProductPackagesTable(attachedDatabase, alias);
  }
}

class ProductPackageData extends DataClass
    implements Insertable<ProductPackageData> {
  final String id;
  final String productId;
  final String packageId;
  final int quantityPerPackageThousandths;
  const ProductPackageData({
    required this.id,
    required this.productId,
    required this.packageId,
    required this.quantityPerPackageThousandths,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['package_id'] = Variable<String>(packageId);
    map['quantity_per_package_thousandths'] = Variable<int>(
      quantityPerPackageThousandths,
    );
    return map;
  }

  ProductPackagesCompanion toCompanion(bool nullToAbsent) {
    return ProductPackagesCompanion(
      id: Value(id),
      productId: Value(productId),
      packageId: Value(packageId),
      quantityPerPackageThousandths: Value(quantityPerPackageThousandths),
    );
  }

  factory ProductPackageData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductPackageData(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      packageId: serializer.fromJson<String>(json['packageId']),
      quantityPerPackageThousandths: serializer.fromJson<int>(
        json['quantityPerPackageThousandths'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'packageId': serializer.toJson<String>(packageId),
      'quantityPerPackageThousandths': serializer.toJson<int>(
        quantityPerPackageThousandths,
      ),
    };
  }

  ProductPackageData copyWith({
    String? id,
    String? productId,
    String? packageId,
    int? quantityPerPackageThousandths,
  }) => ProductPackageData(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    packageId: packageId ?? this.packageId,
    quantityPerPackageThousandths:
        quantityPerPackageThousandths ?? this.quantityPerPackageThousandths,
  );
  ProductPackageData copyWithCompanion(ProductPackagesCompanion data) {
    return ProductPackageData(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      quantityPerPackageThousandths: data.quantityPerPackageThousandths.present
          ? data.quantityPerPackageThousandths.value
          : this.quantityPerPackageThousandths,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductPackageData(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('packageId: $packageId, ')
          ..write(
            'quantityPerPackageThousandths: $quantityPerPackageThousandths',
          )
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productId, packageId, quantityPerPackageThousandths);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductPackageData &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.packageId == this.packageId &&
          other.quantityPerPackageThousandths ==
              this.quantityPerPackageThousandths);
}

class ProductPackagesCompanion extends UpdateCompanion<ProductPackageData> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> packageId;
  final Value<int> quantityPerPackageThousandths;
  final Value<int> rowid;
  const ProductPackagesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.packageId = const Value.absent(),
    this.quantityPerPackageThousandths = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductPackagesCompanion.insert({
    this.id = const Value.absent(),
    required String productId,
    required String packageId,
    required int quantityPerPackageThousandths,
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       packageId = Value(packageId),
       quantityPerPackageThousandths = Value(quantityPerPackageThousandths);
  static Insertable<ProductPackageData> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? packageId,
    Expression<int>? quantityPerPackageThousandths,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (packageId != null) 'package_id': packageId,
      if (quantityPerPackageThousandths != null)
        'quantity_per_package_thousandths': quantityPerPackageThousandths,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductPackagesCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? packageId,
    Value<int>? quantityPerPackageThousandths,
    Value<int>? rowid,
  }) {
    return ProductPackagesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      packageId: packageId ?? this.packageId,
      quantityPerPackageThousandths:
          quantityPerPackageThousandths ?? this.quantityPerPackageThousandths,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (quantityPerPackageThousandths.present) {
      map['quantity_per_package_thousandths'] = Variable<int>(
        quantityPerPackageThousandths.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductPackagesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('packageId: $packageId, ')
          ..write(
            'quantityPerPackageThousandths: $quantityPerPackageThousandths, ',
          )
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VariantAttributesTable extends VariantAttributes
    with TableInfo<$VariantAttributesTable, VariantAttributeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VariantAttributesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    isActive,
    isSystem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'variant_attributes';
  @override
  VerificationContext validateIntegrity(
    Insertable<VariantAttributeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VariantAttributeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VariantAttributeData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
    );
  }

  @override
  $VariantAttributesTable createAlias(String alias) {
    return $VariantAttributesTable(attachedDatabase, alias);
  }
}

class VariantAttributeData extends DataClass
    implements Insertable<VariantAttributeData> {
  final String id;
  final String name;
  final String? description;
  final bool isActive;
  final bool isSystem;
  const VariantAttributeData({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
    required this.isSystem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['is_system'] = Variable<bool>(isSystem);
    return map;
  }

  VariantAttributesCompanion toCompanion(bool nullToAbsent) {
    return VariantAttributesCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isActive: Value(isActive),
      isSystem: Value(isSystem),
    );
  }

  factory VariantAttributeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VariantAttributeData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'isActive': serializer.toJson<bool>(isActive),
      'isSystem': serializer.toJson<bool>(isSystem),
    };
  }

  VariantAttributeData copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    bool? isActive,
    bool? isSystem,
  }) => VariantAttributeData(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    isActive: isActive ?? this.isActive,
    isSystem: isSystem ?? this.isSystem,
  );
  VariantAttributeData copyWithCompanion(VariantAttributesCompanion data) {
    return VariantAttributeData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VariantAttributeData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, isActive, isSystem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VariantAttributeData &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.isActive == this.isActive &&
          other.isSystem == this.isSystem);
}

class VariantAttributesCompanion extends UpdateCompanion<VariantAttributeData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<bool> isActive;
  final Value<bool> isSystem;
  final Value<int> rowid;
  const VariantAttributesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VariantAttributesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<VariantAttributeData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<bool>? isActive,
    Expression<bool>? isSystem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (isActive != null) 'is_active': isActive,
      if (isSystem != null) 'is_system': isSystem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VariantAttributesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<bool>? isActive,
    Value<bool>? isSystem,
    Value<int>? rowid,
  }) {
    return VariantAttributesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VariantAttributesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VariantAttributeValuesTable extends VariantAttributeValues
    with TableInfo<$VariantAttributeValuesTable, VariantAttributeValueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VariantAttributeValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _attributeIdMeta = const VerificationMeta(
    'attributeId',
  );
  @override
  late final GeneratedColumn<String> attributeId = GeneratedColumn<String>(
    'attribute_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES variant_attributes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    attributeId,
    name,
    isActive,
    isSystem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'variant_attribute_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<VariantAttributeValueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('attribute_id')) {
      context.handle(
        _attributeIdMeta,
        attributeId.isAcceptableOrUnknown(
          data['attribute_id']!,
          _attributeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attributeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {attributeId, name},
  ];
  @override
  VariantAttributeValueData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VariantAttributeValueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      attributeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribute_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
    );
  }

  @override
  $VariantAttributeValuesTable createAlias(String alias) {
    return $VariantAttributeValuesTable(attachedDatabase, alias);
  }
}

class VariantAttributeValueData extends DataClass
    implements Insertable<VariantAttributeValueData> {
  final String id;
  final String attributeId;
  final String name;
  final bool isActive;
  final bool isSystem;
  const VariantAttributeValueData({
    required this.id,
    required this.attributeId,
    required this.name,
    required this.isActive,
    required this.isSystem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['attribute_id'] = Variable<String>(attributeId);
    map['name'] = Variable<String>(name);
    map['is_active'] = Variable<bool>(isActive);
    map['is_system'] = Variable<bool>(isSystem);
    return map;
  }

  VariantAttributeValuesCompanion toCompanion(bool nullToAbsent) {
    return VariantAttributeValuesCompanion(
      id: Value(id),
      attributeId: Value(attributeId),
      name: Value(name),
      isActive: Value(isActive),
      isSystem: Value(isSystem),
    );
  }

  factory VariantAttributeValueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VariantAttributeValueData(
      id: serializer.fromJson<String>(json['id']),
      attributeId: serializer.fromJson<String>(json['attributeId']),
      name: serializer.fromJson<String>(json['name']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'attributeId': serializer.toJson<String>(attributeId),
      'name': serializer.toJson<String>(name),
      'isActive': serializer.toJson<bool>(isActive),
      'isSystem': serializer.toJson<bool>(isSystem),
    };
  }

  VariantAttributeValueData copyWith({
    String? id,
    String? attributeId,
    String? name,
    bool? isActive,
    bool? isSystem,
  }) => VariantAttributeValueData(
    id: id ?? this.id,
    attributeId: attributeId ?? this.attributeId,
    name: name ?? this.name,
    isActive: isActive ?? this.isActive,
    isSystem: isSystem ?? this.isSystem,
  );
  VariantAttributeValueData copyWithCompanion(
    VariantAttributeValuesCompanion data,
  ) {
    return VariantAttributeValueData(
      id: data.id.present ? data.id.value : this.id,
      attributeId: data.attributeId.present
          ? data.attributeId.value
          : this.attributeId,
      name: data.name.present ? data.name.value : this.name,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VariantAttributeValueData(')
          ..write('id: $id, ')
          ..write('attributeId: $attributeId, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, attributeId, name, isActive, isSystem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VariantAttributeValueData &&
          other.id == this.id &&
          other.attributeId == this.attributeId &&
          other.name == this.name &&
          other.isActive == this.isActive &&
          other.isSystem == this.isSystem);
}

class VariantAttributeValuesCompanion
    extends UpdateCompanion<VariantAttributeValueData> {
  final Value<String> id;
  final Value<String> attributeId;
  final Value<String> name;
  final Value<bool> isActive;
  final Value<bool> isSystem;
  final Value<int> rowid;
  const VariantAttributeValuesCompanion({
    this.id = const Value.absent(),
    this.attributeId = const Value.absent(),
    this.name = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VariantAttributeValuesCompanion.insert({
    this.id = const Value.absent(),
    required String attributeId,
    required String name,
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : attributeId = Value(attributeId),
       name = Value(name);
  static Insertable<VariantAttributeValueData> custom({
    Expression<String>? id,
    Expression<String>? attributeId,
    Expression<String>? name,
    Expression<bool>? isActive,
    Expression<bool>? isSystem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (attributeId != null) 'attribute_id': attributeId,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
      if (isSystem != null) 'is_system': isSystem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VariantAttributeValuesCompanion copyWith({
    Value<String>? id,
    Value<String>? attributeId,
    Value<String>? name,
    Value<bool>? isActive,
    Value<bool>? isSystem,
    Value<int>? rowid,
  }) {
    return VariantAttributeValuesCompanion(
      id: id ?? this.id,
      attributeId: attributeId ?? this.attributeId,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (attributeId.present) {
      map['attribute_id'] = Variable<String>(attributeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VariantAttributeValuesCompanion(')
          ..write('id: $id, ')
          ..write('attributeId: $attributeId, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductVariantsTable extends ProductVariants
    with TableInfo<$ProductVariantsTable, ProductVariantData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductVariantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _salePriceCentsMeta = const VerificationMeta(
    'salePriceCents',
  );
  @override
  late final GeneratedColumn<int> salePriceCents = GeneratedColumn<int>(
    'sale_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    sku,
    label,
    salePriceCents,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_variants';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductVariantData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    } else if (isInserting) {
      context.missing(_skuMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('sale_price_cents')) {
      context.handle(
        _salePriceCentsMeta,
        salePriceCents.isAcceptableOrUnknown(
          data['sale_price_cents']!,
          _salePriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductVariantData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductVariantData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      salePriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_price_cents'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $ProductVariantsTable createAlias(String alias) {
    return $ProductVariantsTable(attachedDatabase, alias);
  }
}

class ProductVariantData extends DataClass
    implements Insertable<ProductVariantData> {
  final String id;
  final String productId;
  final String sku;
  final String label;
  final int? salePriceCents;
  final bool isActive;
  const ProductVariantData({
    required this.id,
    required this.productId,
    required this.sku,
    required this.label,
    this.salePriceCents,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['sku'] = Variable<String>(sku);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || salePriceCents != null) {
      map['sale_price_cents'] = Variable<int>(salePriceCents);
    }
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  ProductVariantsCompanion toCompanion(bool nullToAbsent) {
    return ProductVariantsCompanion(
      id: Value(id),
      productId: Value(productId),
      sku: Value(sku),
      label: Value(label),
      salePriceCents: salePriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(salePriceCents),
      isActive: Value(isActive),
    );
  }

  factory ProductVariantData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductVariantData(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      sku: serializer.fromJson<String>(json['sku']),
      label: serializer.fromJson<String>(json['label']),
      salePriceCents: serializer.fromJson<int?>(json['salePriceCents']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'sku': serializer.toJson<String>(sku),
      'label': serializer.toJson<String>(label),
      'salePriceCents': serializer.toJson<int?>(salePriceCents),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  ProductVariantData copyWith({
    String? id,
    String? productId,
    String? sku,
    String? label,
    Value<int?> salePriceCents = const Value.absent(),
    bool? isActive,
  }) => ProductVariantData(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    sku: sku ?? this.sku,
    label: label ?? this.label,
    salePriceCents: salePriceCents.present
        ? salePriceCents.value
        : this.salePriceCents,
    isActive: isActive ?? this.isActive,
  );
  ProductVariantData copyWithCompanion(ProductVariantsCompanion data) {
    return ProductVariantData(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      sku: data.sku.present ? data.sku.value : this.sku,
      label: data.label.present ? data.label.value : this.label,
      salePriceCents: data.salePriceCents.present
          ? data.salePriceCents.value
          : this.salePriceCents,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantData(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('sku: $sku, ')
          ..write('label: $label, ')
          ..write('salePriceCents: $salePriceCents, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productId, sku, label, salePriceCents, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductVariantData &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.sku == this.sku &&
          other.label == this.label &&
          other.salePriceCents == this.salePriceCents &&
          other.isActive == this.isActive);
}

class ProductVariantsCompanion extends UpdateCompanion<ProductVariantData> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> sku;
  final Value<String> label;
  final Value<int?> salePriceCents;
  final Value<bool> isActive;
  final Value<int> rowid;
  const ProductVariantsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.sku = const Value.absent(),
    this.label = const Value.absent(),
    this.salePriceCents = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductVariantsCompanion.insert({
    this.id = const Value.absent(),
    required String productId,
    required String sku,
    required String label,
    this.salePriceCents = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       sku = Value(sku),
       label = Value(label);
  static Insertable<ProductVariantData> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? sku,
    Expression<String>? label,
    Expression<int>? salePriceCents,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (sku != null) 'sku': sku,
      if (label != null) 'label': label,
      if (salePriceCents != null) 'sale_price_cents': salePriceCents,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductVariantsCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? sku,
    Value<String>? label,
    Value<int?>? salePriceCents,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return ProductVariantsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      sku: sku ?? this.sku,
      label: label ?? this.label,
      salePriceCents: salePriceCents ?? this.salePriceCents,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (salePriceCents.present) {
      map['sale_price_cents'] = Variable<int>(salePriceCents.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('sku: $sku, ')
          ..write('label: $label, ')
          ..write('salePriceCents: $salePriceCents, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductVariantValuesTable extends ProductVariantValues
    with TableInfo<$ProductVariantValuesTable, ProductVariantValueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductVariantValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _productVariantIdMeta = const VerificationMeta(
    'productVariantId',
  );
  @override
  late final GeneratedColumn<String> productVariantId = GeneratedColumn<String>(
    'product_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_variants (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _attributeValueIdMeta = const VerificationMeta(
    'attributeValueId',
  );
  @override
  late final GeneratedColumn<String> attributeValueId = GeneratedColumn<String>(
    'attribute_value_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES variant_attribute_values (id) ON DELETE RESTRICT',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productVariantId,
    attributeValueId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_variant_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductVariantValueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_variant_id')) {
      context.handle(
        _productVariantIdMeta,
        productVariantId.isAcceptableOrUnknown(
          data['product_variant_id']!,
          _productVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productVariantIdMeta);
    }
    if (data.containsKey('attribute_value_id')) {
      context.handle(
        _attributeValueIdMeta,
        attributeValueId.isAcceptableOrUnknown(
          data['attribute_value_id']!,
          _attributeValueIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attributeValueIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productVariantId, attributeValueId},
  ];
  @override
  ProductVariantValueData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductVariantValueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_variant_id'],
      )!,
      attributeValueId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribute_value_id'],
      )!,
    );
  }

  @override
  $ProductVariantValuesTable createAlias(String alias) {
    return $ProductVariantValuesTable(attachedDatabase, alias);
  }
}

class ProductVariantValueData extends DataClass
    implements Insertable<ProductVariantValueData> {
  final String id;
  final String productVariantId;
  final String attributeValueId;
  const ProductVariantValueData({
    required this.id,
    required this.productVariantId,
    required this.attributeValueId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_variant_id'] = Variable<String>(productVariantId);
    map['attribute_value_id'] = Variable<String>(attributeValueId);
    return map;
  }

  ProductVariantValuesCompanion toCompanion(bool nullToAbsent) {
    return ProductVariantValuesCompanion(
      id: Value(id),
      productVariantId: Value(productVariantId),
      attributeValueId: Value(attributeValueId),
    );
  }

  factory ProductVariantValueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductVariantValueData(
      id: serializer.fromJson<String>(json['id']),
      productVariantId: serializer.fromJson<String>(json['productVariantId']),
      attributeValueId: serializer.fromJson<String>(json['attributeValueId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productVariantId': serializer.toJson<String>(productVariantId),
      'attributeValueId': serializer.toJson<String>(attributeValueId),
    };
  }

  ProductVariantValueData copyWith({
    String? id,
    String? productVariantId,
    String? attributeValueId,
  }) => ProductVariantValueData(
    id: id ?? this.id,
    productVariantId: productVariantId ?? this.productVariantId,
    attributeValueId: attributeValueId ?? this.attributeValueId,
  );
  ProductVariantValueData copyWithCompanion(
    ProductVariantValuesCompanion data,
  ) {
    return ProductVariantValueData(
      id: data.id.present ? data.id.value : this.id,
      productVariantId: data.productVariantId.present
          ? data.productVariantId.value
          : this.productVariantId,
      attributeValueId: data.attributeValueId.present
          ? data.attributeValueId.value
          : this.attributeValueId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantValueData(')
          ..write('id: $id, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('attributeValueId: $attributeValueId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productVariantId, attributeValueId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductVariantValueData &&
          other.id == this.id &&
          other.productVariantId == this.productVariantId &&
          other.attributeValueId == this.attributeValueId);
}

class ProductVariantValuesCompanion
    extends UpdateCompanion<ProductVariantValueData> {
  final Value<String> id;
  final Value<String> productVariantId;
  final Value<String> attributeValueId;
  final Value<int> rowid;
  const ProductVariantValuesCompanion({
    this.id = const Value.absent(),
    this.productVariantId = const Value.absent(),
    this.attributeValueId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductVariantValuesCompanion.insert({
    this.id = const Value.absent(),
    required String productVariantId,
    required String attributeValueId,
    this.rowid = const Value.absent(),
  }) : productVariantId = Value(productVariantId),
       attributeValueId = Value(attributeValueId);
  static Insertable<ProductVariantValueData> custom({
    Expression<String>? id,
    Expression<String>? productVariantId,
    Expression<String>? attributeValueId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productVariantId != null) 'product_variant_id': productVariantId,
      if (attributeValueId != null) 'attribute_value_id': attributeValueId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductVariantValuesCompanion copyWith({
    Value<String>? id,
    Value<String>? productVariantId,
    Value<String>? attributeValueId,
    Value<int>? rowid,
  }) {
    return ProductVariantValuesCompanion(
      id: id ?? this.id,
      productVariantId: productVariantId ?? this.productVariantId,
      attributeValueId: attributeValueId ?? this.attributeValueId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productVariantId.present) {
      map['product_variant_id'] = Variable<String>(productVariantId.value);
    }
    if (attributeValueId.present) {
      map['attribute_value_id'] = Variable<String>(attributeValueId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantValuesCompanion(')
          ..write('id: $id, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('attributeValueId: $attributeValueId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductOptionalAttributesTable extends ProductOptionalAttributes
    with
        TableInfo<
          $ProductOptionalAttributesTable,
          ProductOptionalAttributeData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductOptionalAttributesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _attributeIdMeta = const VerificationMeta(
    'attributeId',
  );
  @override
  late final GeneratedColumn<String> attributeId = GeneratedColumn<String>(
    'attribute_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES variant_attributes (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, productId, attributeId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_optional_attributes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductOptionalAttributeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('attribute_id')) {
      context.handle(
        _attributeIdMeta,
        attributeId.isAcceptableOrUnknown(
          data['attribute_id']!,
          _attributeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attributeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productId, attributeId},
  ];
  @override
  ProductOptionalAttributeData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductOptionalAttributeData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      attributeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribute_id'],
      )!,
    );
  }

  @override
  $ProductOptionalAttributesTable createAlias(String alias) {
    return $ProductOptionalAttributesTable(attachedDatabase, alias);
  }
}

class ProductOptionalAttributeData extends DataClass
    implements Insertable<ProductOptionalAttributeData> {
  final String id;
  final String productId;
  final String attributeId;
  const ProductOptionalAttributeData({
    required this.id,
    required this.productId,
    required this.attributeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['attribute_id'] = Variable<String>(attributeId);
    return map;
  }

  ProductOptionalAttributesCompanion toCompanion(bool nullToAbsent) {
    return ProductOptionalAttributesCompanion(
      id: Value(id),
      productId: Value(productId),
      attributeId: Value(attributeId),
    );
  }

  factory ProductOptionalAttributeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductOptionalAttributeData(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      attributeId: serializer.fromJson<String>(json['attributeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'attributeId': serializer.toJson<String>(attributeId),
    };
  }

  ProductOptionalAttributeData copyWith({
    String? id,
    String? productId,
    String? attributeId,
  }) => ProductOptionalAttributeData(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    attributeId: attributeId ?? this.attributeId,
  );
  ProductOptionalAttributeData copyWithCompanion(
    ProductOptionalAttributesCompanion data,
  ) {
    return ProductOptionalAttributeData(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      attributeId: data.attributeId.present
          ? data.attributeId.value
          : this.attributeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductOptionalAttributeData(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('attributeId: $attributeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productId, attributeId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductOptionalAttributeData &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.attributeId == this.attributeId);
}

class ProductOptionalAttributesCompanion
    extends UpdateCompanion<ProductOptionalAttributeData> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> attributeId;
  final Value<int> rowid;
  const ProductOptionalAttributesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.attributeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductOptionalAttributesCompanion.insert({
    this.id = const Value.absent(),
    required String productId,
    required String attributeId,
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       attributeId = Value(attributeId);
  static Insertable<ProductOptionalAttributeData> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? attributeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (attributeId != null) 'attribute_id': attributeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductOptionalAttributesCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? attributeId,
    Value<int>? rowid,
  }) {
    return ProductOptionalAttributesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      attributeId: attributeId ?? this.attributeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (attributeId.present) {
      map['attribute_id'] = Variable<String>(attributeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductOptionalAttributesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('attributeId: $attributeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeopleTable extends People with TableInfo<$PeopleTable, PersonData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canAttendMeta = const VerificationMeta(
    'canAttend',
  );
  @override
  late final GeneratedColumn<bool> canAttend = GeneratedColumn<bool>(
    'can_attend',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("can_attend" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, alias, canAttend, isActive];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'people';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    }
    if (data.containsKey('can_attend')) {
      context.handle(
        _canAttendMeta,
        canAttend.isAcceptableOrUnknown(data['can_attend']!, _canAttendMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      ),
      canAttend: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_attend'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $PeopleTable createAlias(String alias) {
    return $PeopleTable(attachedDatabase, alias);
  }
}

class PersonData extends DataClass implements Insertable<PersonData> {
  final String id;
  final String name;
  final String? alias;
  final bool canAttend;
  final bool isActive;
  const PersonData({
    required this.id,
    required this.name,
    this.alias,
    required this.canAttend,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || alias != null) {
      map['alias'] = Variable<String>(alias);
    }
    map['can_attend'] = Variable<bool>(canAttend);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  PeopleCompanion toCompanion(bool nullToAbsent) {
    return PeopleCompanion(
      id: Value(id),
      name: Value(name),
      alias: alias == null && nullToAbsent
          ? const Value.absent()
          : Value(alias),
      canAttend: Value(canAttend),
      isActive: Value(isActive),
    );
  }

  factory PersonData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      alias: serializer.fromJson<String?>(json['alias']),
      canAttend: serializer.fromJson<bool>(json['canAttend']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'alias': serializer.toJson<String?>(alias),
      'canAttend': serializer.toJson<bool>(canAttend),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  PersonData copyWith({
    String? id,
    String? name,
    Value<String?> alias = const Value.absent(),
    bool? canAttend,
    bool? isActive,
  }) => PersonData(
    id: id ?? this.id,
    name: name ?? this.name,
    alias: alias.present ? alias.value : this.alias,
    canAttend: canAttend ?? this.canAttend,
    isActive: isActive ?? this.isActive,
  );
  PersonData copyWithCompanion(PeopleCompanion data) {
    return PersonData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      alias: data.alias.present ? data.alias.value : this.alias,
      canAttend: data.canAttend.present ? data.canAttend.value : this.canAttend,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('alias: $alias, ')
          ..write('canAttend: $canAttend, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, alias, canAttend, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonData &&
          other.id == this.id &&
          other.name == this.name &&
          other.alias == this.alias &&
          other.canAttend == this.canAttend &&
          other.isActive == this.isActive);
}

class PeopleCompanion extends UpdateCompanion<PersonData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> alias;
  final Value<bool> canAttend;
  final Value<bool> isActive;
  final Value<int> rowid;
  const PeopleCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.alias = const Value.absent(),
    this.canAttend = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeopleCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.alias = const Value.absent(),
    this.canAttend = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<PersonData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? alias,
    Expression<bool>? canAttend,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (alias != null) 'alias': alias,
      if (canAttend != null) 'can_attend': canAttend,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeopleCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? alias,
    Value<bool>? canAttend,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return PeopleCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      alias: alias ?? this.alias,
      canAttend: canAttend ?? this.canAttend,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (canAttend.present) {
      map['can_attend'] = Variable<bool>(canAttend.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeopleCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('alias: $alias, ')
          ..write('canAttend: $canAttend, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServicePointsTable extends ServicePoints
    with TableInfo<$ServicePointsTable, ServicePointData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServicePointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('America/Merida'),
  );
  static const VerificationMeta _originPointIdMeta = const VerificationMeta(
    'originPointId',
  );
  @override
  late final GeneratedColumn<String> originPointId = GeneratedColumn<String>(
    'origin_point_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES service_points (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    startDate,
    endDate,
    status,
    timezone,
    originPointId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServicePointData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    }
    if (data.containsKey('origin_point_id')) {
      context.handle(
        _originPointIdMeta,
        originPointId.isAcceptableOrUnknown(
          data['origin_point_id']!,
          _originPointIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServicePointData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServicePointData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      originPointId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_point_id'],
      ),
    );
  }

  @override
  $ServicePointsTable createAlias(String alias) {
    return $ServicePointsTable(attachedDatabase, alias);
  }
}

class ServicePointData extends DataClass
    implements Insertable<ServicePointData> {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;
  final String timezone;
  final String? originPointId;
  const ServicePointData({
    required this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.timezone,
    this.originPointId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['status'] = Variable<String>(status);
    map['timezone'] = Variable<String>(timezone);
    if (!nullToAbsent || originPointId != null) {
      map['origin_point_id'] = Variable<String>(originPointId);
    }
    return map;
  }

  ServicePointsCompanion toCompanion(bool nullToAbsent) {
    return ServicePointsCompanion(
      id: Value(id),
      name: Value(name),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      status: Value(status),
      timezone: Value(timezone),
      originPointId: originPointId == null && nullToAbsent
          ? const Value.absent()
          : Value(originPointId),
    );
  }

  factory ServicePointData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServicePointData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      status: serializer.fromJson<String>(json['status']),
      timezone: serializer.fromJson<String>(json['timezone']),
      originPointId: serializer.fromJson<String?>(json['originPointId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'status': serializer.toJson<String>(status),
      'timezone': serializer.toJson<String>(timezone),
      'originPointId': serializer.toJson<String?>(originPointId),
    };
  }

  ServicePointData copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    String? status,
    String? timezone,
    Value<String?> originPointId = const Value.absent(),
  }) => ServicePointData(
    id: id ?? this.id,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    status: status ?? this.status,
    timezone: timezone ?? this.timezone,
    originPointId: originPointId.present
        ? originPointId.value
        : this.originPointId,
  );
  ServicePointData copyWithCompanion(ServicePointsCompanion data) {
    return ServicePointData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      status: data.status.present ? data.status.value : this.status,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      originPointId: data.originPointId.present
          ? data.originPointId.value
          : this.originPointId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServicePointData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('timezone: $timezone, ')
          ..write('originPointId: $originPointId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    startDate,
    endDate,
    status,
    timezone,
    originPointId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServicePointData &&
          other.id == this.id &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.status == this.status &&
          other.timezone == this.timezone &&
          other.originPointId == this.originPointId);
}

class ServicePointsCompanion extends UpdateCompanion<ServicePointData> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<String> status;
  final Value<String> timezone;
  final Value<String?> originPointId;
  final Value<int> rowid;
  const ServicePointsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.status = const Value.absent(),
    this.timezone = const Value.absent(),
    this.originPointId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServicePointsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime startDate,
    this.endDate = const Value.absent(),
    required String status,
    this.timezone = const Value.absent(),
    this.originPointId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       startDate = Value(startDate),
       status = Value(status);
  static Insertable<ServicePointData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<String>? status,
    Expression<String>? timezone,
    Expression<String>? originPointId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (status != null) 'status': status,
      if (timezone != null) 'timezone': timezone,
      if (originPointId != null) 'origin_point_id': originPointId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServicePointsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<String>? status,
    Value<String>? timezone,
    Value<String?>? originPointId,
    Value<int>? rowid,
  }) {
    return ServicePointsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      timezone: timezone ?? this.timezone,
      originPointId: originPointId ?? this.originPointId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (originPointId.present) {
      map['origin_point_id'] = Variable<String>(originPointId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServicePointsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('timezone: $timezone, ')
          ..write('originPointId: $originPointId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PointStocksTable extends PointStocks
    with TableInfo<$PointStocksTable, PointStockData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PointStocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _servicePointIdMeta = const VerificationMeta(
    'servicePointId',
  );
  @override
  late final GeneratedColumn<String> servicePointId = GeneratedColumn<String>(
    'service_point_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES service_points (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_variants (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _warehouseStockThousandthsMeta =
      const VerificationMeta('warehouseStockThousandths');
  @override
  late final GeneratedColumn<int> warehouseStockThousandths =
      GeneratedColumn<int>(
        'warehouse_stock_thousandths',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _salesStockThousandthsMeta =
      const VerificationMeta('salesStockThousandths');
  @override
  late final GeneratedColumn<int> salesStockThousandths = GeneratedColumn<int>(
    'sales_stock_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    servicePointId,
    productId,
    variantId,
    warehouseStockThousandths,
    salesStockThousandths,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'point_stocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PointStockData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('service_point_id')) {
      context.handle(
        _servicePointIdMeta,
        servicePointId.isAcceptableOrUnknown(
          data['service_point_id']!,
          _servicePointIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_servicePointIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    }
    if (data.containsKey('warehouse_stock_thousandths')) {
      context.handle(
        _warehouseStockThousandthsMeta,
        warehouseStockThousandths.isAcceptableOrUnknown(
          data['warehouse_stock_thousandths']!,
          _warehouseStockThousandthsMeta,
        ),
      );
    }
    if (data.containsKey('sales_stock_thousandths')) {
      context.handle(
        _salesStockThousandthsMeta,
        salesStockThousandths.isAcceptableOrUnknown(
          data['sales_stock_thousandths']!,
          _salesStockThousandthsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PointStockData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PointStockData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      servicePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_point_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      ),
      warehouseStockThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warehouse_stock_thousandths'],
      )!,
      salesStockThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sales_stock_thousandths'],
      )!,
    );
  }

  @override
  $PointStocksTable createAlias(String alias) {
    return $PointStocksTable(attachedDatabase, alias);
  }
}

class PointStockData extends DataClass implements Insertable<PointStockData> {
  final String id;
  final String servicePointId;
  final String productId;
  final String? variantId;
  final int warehouseStockThousandths;
  final int salesStockThousandths;
  const PointStockData({
    required this.id,
    required this.servicePointId,
    required this.productId,
    this.variantId,
    required this.warehouseStockThousandths,
    required this.salesStockThousandths,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_point_id'] = Variable<String>(servicePointId);
    map['product_id'] = Variable<String>(productId);
    if (!nullToAbsent || variantId != null) {
      map['variant_id'] = Variable<String>(variantId);
    }
    map['warehouse_stock_thousandths'] = Variable<int>(
      warehouseStockThousandths,
    );
    map['sales_stock_thousandths'] = Variable<int>(salesStockThousandths);
    return map;
  }

  PointStocksCompanion toCompanion(bool nullToAbsent) {
    return PointStocksCompanion(
      id: Value(id),
      servicePointId: Value(servicePointId),
      productId: Value(productId),
      variantId: variantId == null && nullToAbsent
          ? const Value.absent()
          : Value(variantId),
      warehouseStockThousandths: Value(warehouseStockThousandths),
      salesStockThousandths: Value(salesStockThousandths),
    );
  }

  factory PointStockData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PointStockData(
      id: serializer.fromJson<String>(json['id']),
      servicePointId: serializer.fromJson<String>(json['servicePointId']),
      productId: serializer.fromJson<String>(json['productId']),
      variantId: serializer.fromJson<String?>(json['variantId']),
      warehouseStockThousandths: serializer.fromJson<int>(
        json['warehouseStockThousandths'],
      ),
      salesStockThousandths: serializer.fromJson<int>(
        json['salesStockThousandths'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'servicePointId': serializer.toJson<String>(servicePointId),
      'productId': serializer.toJson<String>(productId),
      'variantId': serializer.toJson<String?>(variantId),
      'warehouseStockThousandths': serializer.toJson<int>(
        warehouseStockThousandths,
      ),
      'salesStockThousandths': serializer.toJson<int>(salesStockThousandths),
    };
  }

  PointStockData copyWith({
    String? id,
    String? servicePointId,
    String? productId,
    Value<String?> variantId = const Value.absent(),
    int? warehouseStockThousandths,
    int? salesStockThousandths,
  }) => PointStockData(
    id: id ?? this.id,
    servicePointId: servicePointId ?? this.servicePointId,
    productId: productId ?? this.productId,
    variantId: variantId.present ? variantId.value : this.variantId,
    warehouseStockThousandths:
        warehouseStockThousandths ?? this.warehouseStockThousandths,
    salesStockThousandths: salesStockThousandths ?? this.salesStockThousandths,
  );
  PointStockData copyWithCompanion(PointStocksCompanion data) {
    return PointStockData(
      id: data.id.present ? data.id.value : this.id,
      servicePointId: data.servicePointId.present
          ? data.servicePointId.value
          : this.servicePointId,
      productId: data.productId.present ? data.productId.value : this.productId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      warehouseStockThousandths: data.warehouseStockThousandths.present
          ? data.warehouseStockThousandths.value
          : this.warehouseStockThousandths,
      salesStockThousandths: data.salesStockThousandths.present
          ? data.salesStockThousandths.value
          : this.salesStockThousandths,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PointStockData(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('productId: $productId, ')
          ..write('variantId: $variantId, ')
          ..write('warehouseStockThousandths: $warehouseStockThousandths, ')
          ..write('salesStockThousandths: $salesStockThousandths')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    servicePointId,
    productId,
    variantId,
    warehouseStockThousandths,
    salesStockThousandths,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PointStockData &&
          other.id == this.id &&
          other.servicePointId == this.servicePointId &&
          other.productId == this.productId &&
          other.variantId == this.variantId &&
          other.warehouseStockThousandths == this.warehouseStockThousandths &&
          other.salesStockThousandths == this.salesStockThousandths);
}

class PointStocksCompanion extends UpdateCompanion<PointStockData> {
  final Value<String> id;
  final Value<String> servicePointId;
  final Value<String> productId;
  final Value<String?> variantId;
  final Value<int> warehouseStockThousandths;
  final Value<int> salesStockThousandths;
  final Value<int> rowid;
  const PointStocksCompanion({
    this.id = const Value.absent(),
    this.servicePointId = const Value.absent(),
    this.productId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.warehouseStockThousandths = const Value.absent(),
    this.salesStockThousandths = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PointStocksCompanion.insert({
    this.id = const Value.absent(),
    required String servicePointId,
    required String productId,
    this.variantId = const Value.absent(),
    this.warehouseStockThousandths = const Value.absent(),
    this.salesStockThousandths = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : servicePointId = Value(servicePointId),
       productId = Value(productId);
  static Insertable<PointStockData> custom({
    Expression<String>? id,
    Expression<String>? servicePointId,
    Expression<String>? productId,
    Expression<String>? variantId,
    Expression<int>? warehouseStockThousandths,
    Expression<int>? salesStockThousandths,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (servicePointId != null) 'service_point_id': servicePointId,
      if (productId != null) 'product_id': productId,
      if (variantId != null) 'variant_id': variantId,
      if (warehouseStockThousandths != null)
        'warehouse_stock_thousandths': warehouseStockThousandths,
      if (salesStockThousandths != null)
        'sales_stock_thousandths': salesStockThousandths,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PointStocksCompanion copyWith({
    Value<String>? id,
    Value<String>? servicePointId,
    Value<String>? productId,
    Value<String?>? variantId,
    Value<int>? warehouseStockThousandths,
    Value<int>? salesStockThousandths,
    Value<int>? rowid,
  }) {
    return PointStocksCompanion(
      id: id ?? this.id,
      servicePointId: servicePointId ?? this.servicePointId,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      warehouseStockThousandths:
          warehouseStockThousandths ?? this.warehouseStockThousandths,
      salesStockThousandths:
          salesStockThousandths ?? this.salesStockThousandths,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (servicePointId.present) {
      map['service_point_id'] = Variable<String>(servicePointId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (warehouseStockThousandths.present) {
      map['warehouse_stock_thousandths'] = Variable<int>(
        warehouseStockThousandths.value,
      );
    }
    if (salesStockThousandths.present) {
      map['sales_stock_thousandths'] = Variable<int>(
        salesStockThousandths.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PointStocksCompanion(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('productId: $productId, ')
          ..write('variantId: $variantId, ')
          ..write('warehouseStockThousandths: $warehouseStockThousandths, ')
          ..write('salesStockThousandths: $salesStockThousandths, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkSessionsTable extends WorkSessions
    with TableInfo<$WorkSessionsTable, WorkSessionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _servicePointIdMeta = const VerificationMeta(
    'servicePointId',
  );
  @override
  late final GeneratedColumn<String> servicePointId = GeneratedColumn<String>(
    'service_point_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES service_points (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    servicePointId,
    description,
    openedAt,
    closedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'work_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkSessionData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('service_point_id')) {
      context.handle(
        _servicePointIdMeta,
        servicePointId.isAcceptableOrUnknown(
          data['service_point_id']!,
          _servicePointIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_servicePointIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkSessionData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkSessionData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      servicePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_point_id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
    );
  }

  @override
  $WorkSessionsTable createAlias(String alias) {
    return $WorkSessionsTable(attachedDatabase, alias);
  }
}

class WorkSessionData extends DataClass implements Insertable<WorkSessionData> {
  final String id;
  final String servicePointId;
  final String? description;
  final DateTime openedAt;
  final DateTime? closedAt;
  const WorkSessionData({
    required this.id,
    required this.servicePointId,
    this.description,
    required this.openedAt,
    this.closedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_point_id'] = Variable<String>(servicePointId);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['opened_at'] = Variable<DateTime>(openedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    return map;
  }

  WorkSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkSessionsCompanion(
      id: Value(id),
      servicePointId: Value(servicePointId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      openedAt: Value(openedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
    );
  }

  factory WorkSessionData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkSessionData(
      id: serializer.fromJson<String>(json['id']),
      servicePointId: serializer.fromJson<String>(json['servicePointId']),
      description: serializer.fromJson<String?>(json['description']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'servicePointId': serializer.toJson<String>(servicePointId),
      'description': serializer.toJson<String?>(description),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
    };
  }

  WorkSessionData copyWith({
    String? id,
    String? servicePointId,
    Value<String?> description = const Value.absent(),
    DateTime? openedAt,
    Value<DateTime?> closedAt = const Value.absent(),
  }) => WorkSessionData(
    id: id ?? this.id,
    servicePointId: servicePointId ?? this.servicePointId,
    description: description.present ? description.value : this.description,
    openedAt: openedAt ?? this.openedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
  );
  WorkSessionData copyWithCompanion(WorkSessionsCompanion data) {
    return WorkSessionData(
      id: data.id.present ? data.id.value : this.id,
      servicePointId: data.servicePointId.present
          ? data.servicePointId.value
          : this.servicePointId,
      description: data.description.present
          ? data.description.value
          : this.description,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkSessionData(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('description: $description, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, servicePointId, description, openedAt, closedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkSessionData &&
          other.id == this.id &&
          other.servicePointId == this.servicePointId &&
          other.description == this.description &&
          other.openedAt == this.openedAt &&
          other.closedAt == this.closedAt);
}

class WorkSessionsCompanion extends UpdateCompanion<WorkSessionData> {
  final Value<String> id;
  final Value<String> servicePointId;
  final Value<String?> description;
  final Value<DateTime> openedAt;
  final Value<DateTime?> closedAt;
  final Value<int> rowid;
  const WorkSessionsCompanion({
    this.id = const Value.absent(),
    this.servicePointId = const Value.absent(),
    this.description = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String servicePointId,
    this.description = const Value.absent(),
    required DateTime openedAt,
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : servicePointId = Value(servicePointId),
       openedAt = Value(openedAt);
  static Insertable<WorkSessionData> custom({
    Expression<String>? id,
    Expression<String>? servicePointId,
    Expression<String>? description,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? closedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (servicePointId != null) 'service_point_id': servicePointId,
      if (description != null) 'description': description,
      if (openedAt != null) 'opened_at': openedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? servicePointId,
    Value<String?>? description,
    Value<DateTime>? openedAt,
    Value<DateTime?>? closedAt,
    Value<int>? rowid,
  }) {
    return WorkSessionsCompanion(
      id: id ?? this.id,
      servicePointId: servicePointId ?? this.servicePointId,
      description: description ?? this.description,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (servicePointId.present) {
      map['service_point_id'] = Variable<String>(servicePointId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkSessionsCompanion(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('description: $description, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkShiftsTable extends WorkShifts
    with TableInfo<$WorkShiftsTable, WorkShiftData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkShiftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES work_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    personId,
    label,
    openedAt,
    closedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'work_shifts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkShiftData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkShiftData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkShiftData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
    );
  }

  @override
  $WorkShiftsTable createAlias(String alias) {
    return $WorkShiftsTable(attachedDatabase, alias);
  }
}

class WorkShiftData extends DataClass implements Insertable<WorkShiftData> {
  final String id;
  final String sessionId;
  final String? personId;
  final String? label;
  final DateTime openedAt;
  final DateTime? closedAt;
  const WorkShiftData({
    required this.id,
    required this.sessionId,
    this.personId,
    this.label,
    required this.openedAt,
    this.closedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['opened_at'] = Variable<DateTime>(openedAt);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    return map;
  }

  WorkShiftsCompanion toCompanion(bool nullToAbsent) {
    return WorkShiftsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      openedAt: Value(openedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
    );
  }

  factory WorkShiftData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkShiftData(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      personId: serializer.fromJson<String?>(json['personId']),
      label: serializer.fromJson<String?>(json['label']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'personId': serializer.toJson<String?>(personId),
      'label': serializer.toJson<String?>(label),
      'openedAt': serializer.toJson<DateTime>(openedAt),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
    };
  }

  WorkShiftData copyWith({
    String? id,
    String? sessionId,
    Value<String?> personId = const Value.absent(),
    Value<String?> label = const Value.absent(),
    DateTime? openedAt,
    Value<DateTime?> closedAt = const Value.absent(),
  }) => WorkShiftData(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    personId: personId.present ? personId.value : this.personId,
    label: label.present ? label.value : this.label,
    openedAt: openedAt ?? this.openedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
  );
  WorkShiftData copyWithCompanion(WorkShiftsCompanion data) {
    return WorkShiftData(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      personId: data.personId.present ? data.personId.value : this.personId,
      label: data.label.present ? data.label.value : this.label,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkShiftData(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('personId: $personId, ')
          ..write('label: $label, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, personId, label, openedAt, closedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkShiftData &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.personId == this.personId &&
          other.label == this.label &&
          other.openedAt == this.openedAt &&
          other.closedAt == this.closedAt);
}

class WorkShiftsCompanion extends UpdateCompanion<WorkShiftData> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String?> personId;
  final Value<String?> label;
  final Value<DateTime> openedAt;
  final Value<DateTime?> closedAt;
  final Value<int> rowid;
  const WorkShiftsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.personId = const Value.absent(),
    this.label = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkShiftsCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    this.personId = const Value.absent(),
    this.label = const Value.absent(),
    required DateTime openedAt,
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       openedAt = Value(openedAt);
  static Insertable<WorkShiftData> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? personId,
    Expression<String>? label,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? closedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (personId != null) 'person_id': personId,
      if (label != null) 'label': label,
      if (openedAt != null) 'opened_at': openedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkShiftsCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String?>? personId,
    Value<String?>? label,
    Value<DateTime>? openedAt,
    Value<DateTime?>? closedAt,
    Value<int>? rowid,
  }) {
    return WorkShiftsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      personId: personId ?? this.personId,
      label: label ?? this.label,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkShiftsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('personId: $personId, ')
          ..write('label: $label, ')
          ..write('openedAt: $openedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MovementsTable extends Movements
    with TableInfo<$MovementsTable, MovementData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _servicePointIdMeta = const VerificationMeta(
    'servicePointId',
  );
  @override
  late final GeneratedColumn<String> servicePointId = GeneratedColumn<String>(
    'service_point_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES service_points (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_variants (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _variantLabelMeta = const VerificationMeta(
    'variantLabel',
  );
  @override
  late final GeneratedColumn<String> variantLabel = GeneratedColumn<String>(
    'variant_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id)',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES work_sessions (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES work_shifts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityThousandthsMeta =
      const VerificationMeta('quantityThousandths');
  @override
  late final GeneratedColumn<int> quantityThousandths = GeneratedColumn<int>(
    'quantity_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPositiveMeta = const VerificationMeta(
    'isPositive',
  );
  @override
  late final GeneratedColumn<bool> isPositive = GeneratedColumn<bool>(
    'is_positive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_positive" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _totalCostCentsMeta = const VerificationMeta(
    'totalCostCents',
  );
  @override
  late final GeneratedColumn<int> totalCostCents = GeneratedColumn<int>(
    'total_cost_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    servicePointId,
    productId,
    variantId,
    variantLabel,
    personId,
    sessionId,
    shiftId,
    type,
    zone,
    quantityThousandths,
    isPositive,
    totalCostCents,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<MovementData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('service_point_id')) {
      context.handle(
        _servicePointIdMeta,
        servicePointId.isAcceptableOrUnknown(
          data['service_point_id']!,
          _servicePointIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_servicePointIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    }
    if (data.containsKey('variant_label')) {
      context.handle(
        _variantLabelMeta,
        variantLabel.isAcceptableOrUnknown(
          data['variant_label']!,
          _variantLabelMeta,
        ),
      );
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    if (data.containsKey('quantity_thousandths')) {
      context.handle(
        _quantityThousandthsMeta,
        quantityThousandths.isAcceptableOrUnknown(
          data['quantity_thousandths']!,
          _quantityThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityThousandthsMeta);
    }
    if (data.containsKey('is_positive')) {
      context.handle(
        _isPositiveMeta,
        isPositive.isAcceptableOrUnknown(data['is_positive']!, _isPositiveMeta),
      );
    }
    if (data.containsKey('total_cost_cents')) {
      context.handle(
        _totalCostCentsMeta,
        totalCostCents.isAcceptableOrUnknown(
          data['total_cost_cents']!,
          _totalCostCentsMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MovementData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovementData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      servicePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_point_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      ),
      variantLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_label'],
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      quantityThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_thousandths'],
      )!,
      isPositive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_positive'],
      )!,
      totalCostCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cost_cents'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MovementsTable createAlias(String alias) {
    return $MovementsTable(attachedDatabase, alias);
  }
}

class MovementData extends DataClass implements Insertable<MovementData> {
  final String id;
  final String servicePointId;
  final String productId;
  final String? variantId;
  final String? variantLabel;
  final String? personId;
  final String? sessionId;
  final String? shiftId;
  final String type;
  final String zone;
  final int quantityThousandths;
  final bool isPositive;
  final int? totalCostCents;
  final String? note;
  final DateTime createdAt;
  const MovementData({
    required this.id,
    required this.servicePointId,
    required this.productId,
    this.variantId,
    this.variantLabel,
    this.personId,
    this.sessionId,
    this.shiftId,
    required this.type,
    required this.zone,
    required this.quantityThousandths,
    required this.isPositive,
    this.totalCostCents,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_point_id'] = Variable<String>(servicePointId);
    map['product_id'] = Variable<String>(productId);
    if (!nullToAbsent || variantId != null) {
      map['variant_id'] = Variable<String>(variantId);
    }
    if (!nullToAbsent || variantLabel != null) {
      map['variant_label'] = Variable<String>(variantLabel);
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    if (!nullToAbsent || shiftId != null) {
      map['shift_id'] = Variable<String>(shiftId);
    }
    map['type'] = Variable<String>(type);
    map['zone'] = Variable<String>(zone);
    map['quantity_thousandths'] = Variable<int>(quantityThousandths);
    map['is_positive'] = Variable<bool>(isPositive);
    if (!nullToAbsent || totalCostCents != null) {
      map['total_cost_cents'] = Variable<int>(totalCostCents);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MovementsCompanion toCompanion(bool nullToAbsent) {
    return MovementsCompanion(
      id: Value(id),
      servicePointId: Value(servicePointId),
      productId: Value(productId),
      variantId: variantId == null && nullToAbsent
          ? const Value.absent()
          : Value(variantId),
      variantLabel: variantLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(variantLabel),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      shiftId: shiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftId),
      type: Value(type),
      zone: Value(zone),
      quantityThousandths: Value(quantityThousandths),
      isPositive: Value(isPositive),
      totalCostCents: totalCostCents == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCostCents),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory MovementData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovementData(
      id: serializer.fromJson<String>(json['id']),
      servicePointId: serializer.fromJson<String>(json['servicePointId']),
      productId: serializer.fromJson<String>(json['productId']),
      variantId: serializer.fromJson<String?>(json['variantId']),
      variantLabel: serializer.fromJson<String?>(json['variantLabel']),
      personId: serializer.fromJson<String?>(json['personId']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      shiftId: serializer.fromJson<String?>(json['shiftId']),
      type: serializer.fromJson<String>(json['type']),
      zone: serializer.fromJson<String>(json['zone']),
      quantityThousandths: serializer.fromJson<int>(
        json['quantityThousandths'],
      ),
      isPositive: serializer.fromJson<bool>(json['isPositive']),
      totalCostCents: serializer.fromJson<int?>(json['totalCostCents']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'servicePointId': serializer.toJson<String>(servicePointId),
      'productId': serializer.toJson<String>(productId),
      'variantId': serializer.toJson<String?>(variantId),
      'variantLabel': serializer.toJson<String?>(variantLabel),
      'personId': serializer.toJson<String?>(personId),
      'sessionId': serializer.toJson<String?>(sessionId),
      'shiftId': serializer.toJson<String?>(shiftId),
      'type': serializer.toJson<String>(type),
      'zone': serializer.toJson<String>(zone),
      'quantityThousandths': serializer.toJson<int>(quantityThousandths),
      'isPositive': serializer.toJson<bool>(isPositive),
      'totalCostCents': serializer.toJson<int?>(totalCostCents),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MovementData copyWith({
    String? id,
    String? servicePointId,
    String? productId,
    Value<String?> variantId = const Value.absent(),
    Value<String?> variantLabel = const Value.absent(),
    Value<String?> personId = const Value.absent(),
    Value<String?> sessionId = const Value.absent(),
    Value<String?> shiftId = const Value.absent(),
    String? type,
    String? zone,
    int? quantityThousandths,
    bool? isPositive,
    Value<int?> totalCostCents = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => MovementData(
    id: id ?? this.id,
    servicePointId: servicePointId ?? this.servicePointId,
    productId: productId ?? this.productId,
    variantId: variantId.present ? variantId.value : this.variantId,
    variantLabel: variantLabel.present ? variantLabel.value : this.variantLabel,
    personId: personId.present ? personId.value : this.personId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    shiftId: shiftId.present ? shiftId.value : this.shiftId,
    type: type ?? this.type,
    zone: zone ?? this.zone,
    quantityThousandths: quantityThousandths ?? this.quantityThousandths,
    isPositive: isPositive ?? this.isPositive,
    totalCostCents: totalCostCents.present
        ? totalCostCents.value
        : this.totalCostCents,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  MovementData copyWithCompanion(MovementsCompanion data) {
    return MovementData(
      id: data.id.present ? data.id.value : this.id,
      servicePointId: data.servicePointId.present
          ? data.servicePointId.value
          : this.servicePointId,
      productId: data.productId.present ? data.productId.value : this.productId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      variantLabel: data.variantLabel.present
          ? data.variantLabel.value
          : this.variantLabel,
      personId: data.personId.present ? data.personId.value : this.personId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      type: data.type.present ? data.type.value : this.type,
      zone: data.zone.present ? data.zone.value : this.zone,
      quantityThousandths: data.quantityThousandths.present
          ? data.quantityThousandths.value
          : this.quantityThousandths,
      isPositive: data.isPositive.present
          ? data.isPositive.value
          : this.isPositive,
      totalCostCents: data.totalCostCents.present
          ? data.totalCostCents.value
          : this.totalCostCents,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MovementData(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('productId: $productId, ')
          ..write('variantId: $variantId, ')
          ..write('variantLabel: $variantLabel, ')
          ..write('personId: $personId, ')
          ..write('sessionId: $sessionId, ')
          ..write('shiftId: $shiftId, ')
          ..write('type: $type, ')
          ..write('zone: $zone, ')
          ..write('quantityThousandths: $quantityThousandths, ')
          ..write('isPositive: $isPositive, ')
          ..write('totalCostCents: $totalCostCents, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    servicePointId,
    productId,
    variantId,
    variantLabel,
    personId,
    sessionId,
    shiftId,
    type,
    zone,
    quantityThousandths,
    isPositive,
    totalCostCents,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovementData &&
          other.id == this.id &&
          other.servicePointId == this.servicePointId &&
          other.productId == this.productId &&
          other.variantId == this.variantId &&
          other.variantLabel == this.variantLabel &&
          other.personId == this.personId &&
          other.sessionId == this.sessionId &&
          other.shiftId == this.shiftId &&
          other.type == this.type &&
          other.zone == this.zone &&
          other.quantityThousandths == this.quantityThousandths &&
          other.isPositive == this.isPositive &&
          other.totalCostCents == this.totalCostCents &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class MovementsCompanion extends UpdateCompanion<MovementData> {
  final Value<String> id;
  final Value<String> servicePointId;
  final Value<String> productId;
  final Value<String?> variantId;
  final Value<String?> variantLabel;
  final Value<String?> personId;
  final Value<String?> sessionId;
  final Value<String?> shiftId;
  final Value<String> type;
  final Value<String> zone;
  final Value<int> quantityThousandths;
  final Value<bool> isPositive;
  final Value<int?> totalCostCents;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MovementsCompanion({
    this.id = const Value.absent(),
    this.servicePointId = const Value.absent(),
    this.productId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.variantLabel = const Value.absent(),
    this.personId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.type = const Value.absent(),
    this.zone = const Value.absent(),
    this.quantityThousandths = const Value.absent(),
    this.isPositive = const Value.absent(),
    this.totalCostCents = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MovementsCompanion.insert({
    this.id = const Value.absent(),
    required String servicePointId,
    required String productId,
    this.variantId = const Value.absent(),
    this.variantLabel = const Value.absent(),
    this.personId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.shiftId = const Value.absent(),
    required String type,
    required String zone,
    required int quantityThousandths,
    this.isPositive = const Value.absent(),
    this.totalCostCents = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : servicePointId = Value(servicePointId),
       productId = Value(productId),
       type = Value(type),
       zone = Value(zone),
       quantityThousandths = Value(quantityThousandths),
       createdAt = Value(createdAt);
  static Insertable<MovementData> custom({
    Expression<String>? id,
    Expression<String>? servicePointId,
    Expression<String>? productId,
    Expression<String>? variantId,
    Expression<String>? variantLabel,
    Expression<String>? personId,
    Expression<String>? sessionId,
    Expression<String>? shiftId,
    Expression<String>? type,
    Expression<String>? zone,
    Expression<int>? quantityThousandths,
    Expression<bool>? isPositive,
    Expression<int>? totalCostCents,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (servicePointId != null) 'service_point_id': servicePointId,
      if (productId != null) 'product_id': productId,
      if (variantId != null) 'variant_id': variantId,
      if (variantLabel != null) 'variant_label': variantLabel,
      if (personId != null) 'person_id': personId,
      if (sessionId != null) 'session_id': sessionId,
      if (shiftId != null) 'shift_id': shiftId,
      if (type != null) 'type': type,
      if (zone != null) 'zone': zone,
      if (quantityThousandths != null)
        'quantity_thousandths': quantityThousandths,
      if (isPositive != null) 'is_positive': isPositive,
      if (totalCostCents != null) 'total_cost_cents': totalCostCents,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? servicePointId,
    Value<String>? productId,
    Value<String?>? variantId,
    Value<String?>? variantLabel,
    Value<String?>? personId,
    Value<String?>? sessionId,
    Value<String?>? shiftId,
    Value<String>? type,
    Value<String>? zone,
    Value<int>? quantityThousandths,
    Value<bool>? isPositive,
    Value<int?>? totalCostCents,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MovementsCompanion(
      id: id ?? this.id,
      servicePointId: servicePointId ?? this.servicePointId,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      variantLabel: variantLabel ?? this.variantLabel,
      personId: personId ?? this.personId,
      sessionId: sessionId ?? this.sessionId,
      shiftId: shiftId ?? this.shiftId,
      type: type ?? this.type,
      zone: zone ?? this.zone,
      quantityThousandths: quantityThousandths ?? this.quantityThousandths,
      isPositive: isPositive ?? this.isPositive,
      totalCostCents: totalCostCents ?? this.totalCostCents,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (servicePointId.present) {
      map['service_point_id'] = Variable<String>(servicePointId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (variantLabel.present) {
      map['variant_label'] = Variable<String>(variantLabel.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (quantityThousandths.present) {
      map['quantity_thousandths'] = Variable<int>(quantityThousandths.value);
    }
    if (isPositive.present) {
      map['is_positive'] = Variable<bool>(isPositive.value);
    }
    if (totalCostCents.present) {
      map['total_cost_cents'] = Variable<int>(totalCostCents.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovementsCompanion(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('productId: $productId, ')
          ..write('variantId: $variantId, ')
          ..write('variantLabel: $variantLabel, ')
          ..write('personId: $personId, ')
          ..write('sessionId: $sessionId, ')
          ..write('shiftId: $shiftId, ')
          ..write('type: $type, ')
          ..write('zone: $zone, ')
          ..write('quantityThousandths: $quantityThousandths, ')
          ..write('isPositive: $isPositive, ')
          ..write('totalCostCents: $totalCostCents, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReconciliationSnapshotsTable extends ReconciliationSnapshots
    with TableInfo<$ReconciliationSnapshotsTable, ReconciliationSnapshotData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReconciliationSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _servicePointIdMeta = const VerificationMeta(
    'servicePointId',
  );
  @override
  late final GeneratedColumn<String> servicePointId = GeneratedColumn<String>(
    'service_point_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES service_points (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_variants (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _countTargetMeta = const VerificationMeta(
    'countTarget',
  );
  @override
  late final GeneratedColumn<String> countTarget = GeneratedColumn<String>(
    'count_target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('TOTAL'),
  );
  static const VerificationMeta _scopeLabelMeta = const VerificationMeta(
    'scopeLabel',
  );
  @override
  late final GeneratedColumn<String> scopeLabel = GeneratedColumn<String>(
    'scope_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUnitMeta = const VerificationMeta(
    'baseUnit',
  );
  @override
  late final GeneratedColumn<String> baseUnit = GeneratedColumn<String>(
    'base_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowDecimalsMeta = const VerificationMeta(
    'allowDecimals',
  );
  @override
  late final GeneratedColumn<bool> allowDecimals = GeneratedColumn<bool>(
    'allow_decimals',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_decimals" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _entriesThousandthsMeta =
      const VerificationMeta('entriesThousandths');
  @override
  late final GeneratedColumn<int> entriesThousandths = GeneratedColumn<int>(
    'entries_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _salesThousandthsMeta = const VerificationMeta(
    'salesThousandths',
  );
  @override
  late final GeneratedColumn<int> salesThousandths = GeneratedColumn<int>(
    'sales_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _otherOutThousandthsMeta =
      const VerificationMeta('otherOutThousandths');
  @override
  late final GeneratedColumn<int> otherOutThousandths = GeneratedColumn<int>(
    'other_out_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedWarehouseThousandthsMeta =
      const VerificationMeta('expectedWarehouseThousandths');
  @override
  late final GeneratedColumn<int> expectedWarehouseThousandths =
      GeneratedColumn<int>(
        'expected_warehouse_thousandths',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _expectedSalesThousandthsMeta =
      const VerificationMeta('expectedSalesThousandths');
  @override
  late final GeneratedColumn<int> expectedSalesThousandths =
      GeneratedColumn<int>(
        'expected_sales_thousandths',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _manualCountThousandthsMeta =
      const VerificationMeta('manualCountThousandths');
  @override
  late final GeneratedColumn<int> manualCountThousandths = GeneratedColumn<int>(
    'manual_count_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _differenceThousandthsMeta =
      const VerificationMeta('differenceThousandths');
  @override
  late final GeneratedColumn<int> differenceThousandths = GeneratedColumn<int>(
    'difference_thousandths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    servicePointId,
    categoryId,
    productId,
    variantId,
    countTarget,
    scopeLabel,
    baseUnit,
    allowDecimals,
    entriesThousandths,
    salesThousandths,
    otherOutThousandths,
    expectedWarehouseThousandths,
    expectedSalesThousandths,
    manualCountThousandths,
    differenceThousandths,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reconciliation_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReconciliationSnapshotData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('service_point_id')) {
      context.handle(
        _servicePointIdMeta,
        servicePointId.isAcceptableOrUnknown(
          data['service_point_id']!,
          _servicePointIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_servicePointIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    }
    if (data.containsKey('count_target')) {
      context.handle(
        _countTargetMeta,
        countTarget.isAcceptableOrUnknown(
          data['count_target']!,
          _countTargetMeta,
        ),
      );
    }
    if (data.containsKey('scope_label')) {
      context.handle(
        _scopeLabelMeta,
        scopeLabel.isAcceptableOrUnknown(data['scope_label']!, _scopeLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeLabelMeta);
    }
    if (data.containsKey('base_unit')) {
      context.handle(
        _baseUnitMeta,
        baseUnit.isAcceptableOrUnknown(data['base_unit']!, _baseUnitMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUnitMeta);
    }
    if (data.containsKey('allow_decimals')) {
      context.handle(
        _allowDecimalsMeta,
        allowDecimals.isAcceptableOrUnknown(
          data['allow_decimals']!,
          _allowDecimalsMeta,
        ),
      );
    }
    if (data.containsKey('entries_thousandths')) {
      context.handle(
        _entriesThousandthsMeta,
        entriesThousandths.isAcceptableOrUnknown(
          data['entries_thousandths']!,
          _entriesThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entriesThousandthsMeta);
    }
    if (data.containsKey('sales_thousandths')) {
      context.handle(
        _salesThousandthsMeta,
        salesThousandths.isAcceptableOrUnknown(
          data['sales_thousandths']!,
          _salesThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_salesThousandthsMeta);
    }
    if (data.containsKey('other_out_thousandths')) {
      context.handle(
        _otherOutThousandthsMeta,
        otherOutThousandths.isAcceptableOrUnknown(
          data['other_out_thousandths']!,
          _otherOutThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_otherOutThousandthsMeta);
    }
    if (data.containsKey('expected_warehouse_thousandths')) {
      context.handle(
        _expectedWarehouseThousandthsMeta,
        expectedWarehouseThousandths.isAcceptableOrUnknown(
          data['expected_warehouse_thousandths']!,
          _expectedWarehouseThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedWarehouseThousandthsMeta);
    }
    if (data.containsKey('expected_sales_thousandths')) {
      context.handle(
        _expectedSalesThousandthsMeta,
        expectedSalesThousandths.isAcceptableOrUnknown(
          data['expected_sales_thousandths']!,
          _expectedSalesThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedSalesThousandthsMeta);
    }
    if (data.containsKey('manual_count_thousandths')) {
      context.handle(
        _manualCountThousandthsMeta,
        manualCountThousandths.isAcceptableOrUnknown(
          data['manual_count_thousandths']!,
          _manualCountThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manualCountThousandthsMeta);
    }
    if (data.containsKey('difference_thousandths')) {
      context.handle(
        _differenceThousandthsMeta,
        differenceThousandths.isAcceptableOrUnknown(
          data['difference_thousandths']!,
          _differenceThousandthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_differenceThousandthsMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReconciliationSnapshotData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReconciliationSnapshotData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      servicePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_point_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      ),
      countTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}count_target'],
      )!,
      scopeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_label'],
      )!,
      baseUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_unit'],
      )!,
      allowDecimals: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_decimals'],
      )!,
      entriesThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entries_thousandths'],
      )!,
      salesThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sales_thousandths'],
      )!,
      otherOutThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}other_out_thousandths'],
      )!,
      expectedWarehouseThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_warehouse_thousandths'],
      )!,
      expectedSalesThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_sales_thousandths'],
      )!,
      manualCountThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}manual_count_thousandths'],
      )!,
      differenceThousandths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difference_thousandths'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReconciliationSnapshotsTable createAlias(String alias) {
    return $ReconciliationSnapshotsTable(attachedDatabase, alias);
  }
}

class ReconciliationSnapshotData extends DataClass
    implements Insertable<ReconciliationSnapshotData> {
  final String id;
  final String servicePointId;
  final String? categoryId;
  final String? productId;
  final String? variantId;
  final String countTarget;
  final String scopeLabel;
  final String baseUnit;
  final bool allowDecimals;
  final int entriesThousandths;
  final int salesThousandths;
  final int otherOutThousandths;
  final int expectedWarehouseThousandths;
  final int expectedSalesThousandths;
  final int manualCountThousandths;
  final int differenceThousandths;
  final String? note;
  final DateTime createdAt;
  const ReconciliationSnapshotData({
    required this.id,
    required this.servicePointId,
    this.categoryId,
    this.productId,
    this.variantId,
    required this.countTarget,
    required this.scopeLabel,
    required this.baseUnit,
    required this.allowDecimals,
    required this.entriesThousandths,
    required this.salesThousandths,
    required this.otherOutThousandths,
    required this.expectedWarehouseThousandths,
    required this.expectedSalesThousandths,
    required this.manualCountThousandths,
    required this.differenceThousandths,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_point_id'] = Variable<String>(servicePointId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || variantId != null) {
      map['variant_id'] = Variable<String>(variantId);
    }
    map['count_target'] = Variable<String>(countTarget);
    map['scope_label'] = Variable<String>(scopeLabel);
    map['base_unit'] = Variable<String>(baseUnit);
    map['allow_decimals'] = Variable<bool>(allowDecimals);
    map['entries_thousandths'] = Variable<int>(entriesThousandths);
    map['sales_thousandths'] = Variable<int>(salesThousandths);
    map['other_out_thousandths'] = Variable<int>(otherOutThousandths);
    map['expected_warehouse_thousandths'] = Variable<int>(
      expectedWarehouseThousandths,
    );
    map['expected_sales_thousandths'] = Variable<int>(expectedSalesThousandths);
    map['manual_count_thousandths'] = Variable<int>(manualCountThousandths);
    map['difference_thousandths'] = Variable<int>(differenceThousandths);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReconciliationSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return ReconciliationSnapshotsCompanion(
      id: Value(id),
      servicePointId: Value(servicePointId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      variantId: variantId == null && nullToAbsent
          ? const Value.absent()
          : Value(variantId),
      countTarget: Value(countTarget),
      scopeLabel: Value(scopeLabel),
      baseUnit: Value(baseUnit),
      allowDecimals: Value(allowDecimals),
      entriesThousandths: Value(entriesThousandths),
      salesThousandths: Value(salesThousandths),
      otherOutThousandths: Value(otherOutThousandths),
      expectedWarehouseThousandths: Value(expectedWarehouseThousandths),
      expectedSalesThousandths: Value(expectedSalesThousandths),
      manualCountThousandths: Value(manualCountThousandths),
      differenceThousandths: Value(differenceThousandths),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory ReconciliationSnapshotData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReconciliationSnapshotData(
      id: serializer.fromJson<String>(json['id']),
      servicePointId: serializer.fromJson<String>(json['servicePointId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      productId: serializer.fromJson<String?>(json['productId']),
      variantId: serializer.fromJson<String?>(json['variantId']),
      countTarget: serializer.fromJson<String>(json['countTarget']),
      scopeLabel: serializer.fromJson<String>(json['scopeLabel']),
      baseUnit: serializer.fromJson<String>(json['baseUnit']),
      allowDecimals: serializer.fromJson<bool>(json['allowDecimals']),
      entriesThousandths: serializer.fromJson<int>(json['entriesThousandths']),
      salesThousandths: serializer.fromJson<int>(json['salesThousandths']),
      otherOutThousandths: serializer.fromJson<int>(
        json['otherOutThousandths'],
      ),
      expectedWarehouseThousandths: serializer.fromJson<int>(
        json['expectedWarehouseThousandths'],
      ),
      expectedSalesThousandths: serializer.fromJson<int>(
        json['expectedSalesThousandths'],
      ),
      manualCountThousandths: serializer.fromJson<int>(
        json['manualCountThousandths'],
      ),
      differenceThousandths: serializer.fromJson<int>(
        json['differenceThousandths'],
      ),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'servicePointId': serializer.toJson<String>(servicePointId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'productId': serializer.toJson<String?>(productId),
      'variantId': serializer.toJson<String?>(variantId),
      'countTarget': serializer.toJson<String>(countTarget),
      'scopeLabel': serializer.toJson<String>(scopeLabel),
      'baseUnit': serializer.toJson<String>(baseUnit),
      'allowDecimals': serializer.toJson<bool>(allowDecimals),
      'entriesThousandths': serializer.toJson<int>(entriesThousandths),
      'salesThousandths': serializer.toJson<int>(salesThousandths),
      'otherOutThousandths': serializer.toJson<int>(otherOutThousandths),
      'expectedWarehouseThousandths': serializer.toJson<int>(
        expectedWarehouseThousandths,
      ),
      'expectedSalesThousandths': serializer.toJson<int>(
        expectedSalesThousandths,
      ),
      'manualCountThousandths': serializer.toJson<int>(manualCountThousandths),
      'differenceThousandths': serializer.toJson<int>(differenceThousandths),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReconciliationSnapshotData copyWith({
    String? id,
    String? servicePointId,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> productId = const Value.absent(),
    Value<String?> variantId = const Value.absent(),
    String? countTarget,
    String? scopeLabel,
    String? baseUnit,
    bool? allowDecimals,
    int? entriesThousandths,
    int? salesThousandths,
    int? otherOutThousandths,
    int? expectedWarehouseThousandths,
    int? expectedSalesThousandths,
    int? manualCountThousandths,
    int? differenceThousandths,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => ReconciliationSnapshotData(
    id: id ?? this.id,
    servicePointId: servicePointId ?? this.servicePointId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    productId: productId.present ? productId.value : this.productId,
    variantId: variantId.present ? variantId.value : this.variantId,
    countTarget: countTarget ?? this.countTarget,
    scopeLabel: scopeLabel ?? this.scopeLabel,
    baseUnit: baseUnit ?? this.baseUnit,
    allowDecimals: allowDecimals ?? this.allowDecimals,
    entriesThousandths: entriesThousandths ?? this.entriesThousandths,
    salesThousandths: salesThousandths ?? this.salesThousandths,
    otherOutThousandths: otherOutThousandths ?? this.otherOutThousandths,
    expectedWarehouseThousandths:
        expectedWarehouseThousandths ?? this.expectedWarehouseThousandths,
    expectedSalesThousandths:
        expectedSalesThousandths ?? this.expectedSalesThousandths,
    manualCountThousandths:
        manualCountThousandths ?? this.manualCountThousandths,
    differenceThousandths: differenceThousandths ?? this.differenceThousandths,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  ReconciliationSnapshotData copyWithCompanion(
    ReconciliationSnapshotsCompanion data,
  ) {
    return ReconciliationSnapshotData(
      id: data.id.present ? data.id.value : this.id,
      servicePointId: data.servicePointId.present
          ? data.servicePointId.value
          : this.servicePointId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      productId: data.productId.present ? data.productId.value : this.productId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      countTarget: data.countTarget.present
          ? data.countTarget.value
          : this.countTarget,
      scopeLabel: data.scopeLabel.present
          ? data.scopeLabel.value
          : this.scopeLabel,
      baseUnit: data.baseUnit.present ? data.baseUnit.value : this.baseUnit,
      allowDecimals: data.allowDecimals.present
          ? data.allowDecimals.value
          : this.allowDecimals,
      entriesThousandths: data.entriesThousandths.present
          ? data.entriesThousandths.value
          : this.entriesThousandths,
      salesThousandths: data.salesThousandths.present
          ? data.salesThousandths.value
          : this.salesThousandths,
      otherOutThousandths: data.otherOutThousandths.present
          ? data.otherOutThousandths.value
          : this.otherOutThousandths,
      expectedWarehouseThousandths: data.expectedWarehouseThousandths.present
          ? data.expectedWarehouseThousandths.value
          : this.expectedWarehouseThousandths,
      expectedSalesThousandths: data.expectedSalesThousandths.present
          ? data.expectedSalesThousandths.value
          : this.expectedSalesThousandths,
      manualCountThousandths: data.manualCountThousandths.present
          ? data.manualCountThousandths.value
          : this.manualCountThousandths,
      differenceThousandths: data.differenceThousandths.present
          ? data.differenceThousandths.value
          : this.differenceThousandths,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationSnapshotData(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('categoryId: $categoryId, ')
          ..write('productId: $productId, ')
          ..write('variantId: $variantId, ')
          ..write('countTarget: $countTarget, ')
          ..write('scopeLabel: $scopeLabel, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('allowDecimals: $allowDecimals, ')
          ..write('entriesThousandths: $entriesThousandths, ')
          ..write('salesThousandths: $salesThousandths, ')
          ..write('otherOutThousandths: $otherOutThousandths, ')
          ..write(
            'expectedWarehouseThousandths: $expectedWarehouseThousandths, ',
          )
          ..write('expectedSalesThousandths: $expectedSalesThousandths, ')
          ..write('manualCountThousandths: $manualCountThousandths, ')
          ..write('differenceThousandths: $differenceThousandths, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    servicePointId,
    categoryId,
    productId,
    variantId,
    countTarget,
    scopeLabel,
    baseUnit,
    allowDecimals,
    entriesThousandths,
    salesThousandths,
    otherOutThousandths,
    expectedWarehouseThousandths,
    expectedSalesThousandths,
    manualCountThousandths,
    differenceThousandths,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReconciliationSnapshotData &&
          other.id == this.id &&
          other.servicePointId == this.servicePointId &&
          other.categoryId == this.categoryId &&
          other.productId == this.productId &&
          other.variantId == this.variantId &&
          other.countTarget == this.countTarget &&
          other.scopeLabel == this.scopeLabel &&
          other.baseUnit == this.baseUnit &&
          other.allowDecimals == this.allowDecimals &&
          other.entriesThousandths == this.entriesThousandths &&
          other.salesThousandths == this.salesThousandths &&
          other.otherOutThousandths == this.otherOutThousandths &&
          other.expectedWarehouseThousandths ==
              this.expectedWarehouseThousandths &&
          other.expectedSalesThousandths == this.expectedSalesThousandths &&
          other.manualCountThousandths == this.manualCountThousandths &&
          other.differenceThousandths == this.differenceThousandths &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class ReconciliationSnapshotsCompanion
    extends UpdateCompanion<ReconciliationSnapshotData> {
  final Value<String> id;
  final Value<String> servicePointId;
  final Value<String?> categoryId;
  final Value<String?> productId;
  final Value<String?> variantId;
  final Value<String> countTarget;
  final Value<String> scopeLabel;
  final Value<String> baseUnit;
  final Value<bool> allowDecimals;
  final Value<int> entriesThousandths;
  final Value<int> salesThousandths;
  final Value<int> otherOutThousandths;
  final Value<int> expectedWarehouseThousandths;
  final Value<int> expectedSalesThousandths;
  final Value<int> manualCountThousandths;
  final Value<int> differenceThousandths;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ReconciliationSnapshotsCompanion({
    this.id = const Value.absent(),
    this.servicePointId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.productId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.countTarget = const Value.absent(),
    this.scopeLabel = const Value.absent(),
    this.baseUnit = const Value.absent(),
    this.allowDecimals = const Value.absent(),
    this.entriesThousandths = const Value.absent(),
    this.salesThousandths = const Value.absent(),
    this.otherOutThousandths = const Value.absent(),
    this.expectedWarehouseThousandths = const Value.absent(),
    this.expectedSalesThousandths = const Value.absent(),
    this.manualCountThousandths = const Value.absent(),
    this.differenceThousandths = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReconciliationSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required String servicePointId,
    this.categoryId = const Value.absent(),
    this.productId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.countTarget = const Value.absent(),
    required String scopeLabel,
    required String baseUnit,
    this.allowDecimals = const Value.absent(),
    required int entriesThousandths,
    required int salesThousandths,
    required int otherOutThousandths,
    required int expectedWarehouseThousandths,
    required int expectedSalesThousandths,
    required int manualCountThousandths,
    required int differenceThousandths,
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : servicePointId = Value(servicePointId),
       scopeLabel = Value(scopeLabel),
       baseUnit = Value(baseUnit),
       entriesThousandths = Value(entriesThousandths),
       salesThousandths = Value(salesThousandths),
       otherOutThousandths = Value(otherOutThousandths),
       expectedWarehouseThousandths = Value(expectedWarehouseThousandths),
       expectedSalesThousandths = Value(expectedSalesThousandths),
       manualCountThousandths = Value(manualCountThousandths),
       differenceThousandths = Value(differenceThousandths),
       createdAt = Value(createdAt);
  static Insertable<ReconciliationSnapshotData> custom({
    Expression<String>? id,
    Expression<String>? servicePointId,
    Expression<String>? categoryId,
    Expression<String>? productId,
    Expression<String>? variantId,
    Expression<String>? countTarget,
    Expression<String>? scopeLabel,
    Expression<String>? baseUnit,
    Expression<bool>? allowDecimals,
    Expression<int>? entriesThousandths,
    Expression<int>? salesThousandths,
    Expression<int>? otherOutThousandths,
    Expression<int>? expectedWarehouseThousandths,
    Expression<int>? expectedSalesThousandths,
    Expression<int>? manualCountThousandths,
    Expression<int>? differenceThousandths,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (servicePointId != null) 'service_point_id': servicePointId,
      if (categoryId != null) 'category_id': categoryId,
      if (productId != null) 'product_id': productId,
      if (variantId != null) 'variant_id': variantId,
      if (countTarget != null) 'count_target': countTarget,
      if (scopeLabel != null) 'scope_label': scopeLabel,
      if (baseUnit != null) 'base_unit': baseUnit,
      if (allowDecimals != null) 'allow_decimals': allowDecimals,
      if (entriesThousandths != null) 'entries_thousandths': entriesThousandths,
      if (salesThousandths != null) 'sales_thousandths': salesThousandths,
      if (otherOutThousandths != null)
        'other_out_thousandths': otherOutThousandths,
      if (expectedWarehouseThousandths != null)
        'expected_warehouse_thousandths': expectedWarehouseThousandths,
      if (expectedSalesThousandths != null)
        'expected_sales_thousandths': expectedSalesThousandths,
      if (manualCountThousandths != null)
        'manual_count_thousandths': manualCountThousandths,
      if (differenceThousandths != null)
        'difference_thousandths': differenceThousandths,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReconciliationSnapshotsCompanion copyWith({
    Value<String>? id,
    Value<String>? servicePointId,
    Value<String?>? categoryId,
    Value<String?>? productId,
    Value<String?>? variantId,
    Value<String>? countTarget,
    Value<String>? scopeLabel,
    Value<String>? baseUnit,
    Value<bool>? allowDecimals,
    Value<int>? entriesThousandths,
    Value<int>? salesThousandths,
    Value<int>? otherOutThousandths,
    Value<int>? expectedWarehouseThousandths,
    Value<int>? expectedSalesThousandths,
    Value<int>? manualCountThousandths,
    Value<int>? differenceThousandths,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ReconciliationSnapshotsCompanion(
      id: id ?? this.id,
      servicePointId: servicePointId ?? this.servicePointId,
      categoryId: categoryId ?? this.categoryId,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      countTarget: countTarget ?? this.countTarget,
      scopeLabel: scopeLabel ?? this.scopeLabel,
      baseUnit: baseUnit ?? this.baseUnit,
      allowDecimals: allowDecimals ?? this.allowDecimals,
      entriesThousandths: entriesThousandths ?? this.entriesThousandths,
      salesThousandths: salesThousandths ?? this.salesThousandths,
      otherOutThousandths: otherOutThousandths ?? this.otherOutThousandths,
      expectedWarehouseThousandths:
          expectedWarehouseThousandths ?? this.expectedWarehouseThousandths,
      expectedSalesThousandths:
          expectedSalesThousandths ?? this.expectedSalesThousandths,
      manualCountThousandths:
          manualCountThousandths ?? this.manualCountThousandths,
      differenceThousandths:
          differenceThousandths ?? this.differenceThousandths,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (servicePointId.present) {
      map['service_point_id'] = Variable<String>(servicePointId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (countTarget.present) {
      map['count_target'] = Variable<String>(countTarget.value);
    }
    if (scopeLabel.present) {
      map['scope_label'] = Variable<String>(scopeLabel.value);
    }
    if (baseUnit.present) {
      map['base_unit'] = Variable<String>(baseUnit.value);
    }
    if (allowDecimals.present) {
      map['allow_decimals'] = Variable<bool>(allowDecimals.value);
    }
    if (entriesThousandths.present) {
      map['entries_thousandths'] = Variable<int>(entriesThousandths.value);
    }
    if (salesThousandths.present) {
      map['sales_thousandths'] = Variable<int>(salesThousandths.value);
    }
    if (otherOutThousandths.present) {
      map['other_out_thousandths'] = Variable<int>(otherOutThousandths.value);
    }
    if (expectedWarehouseThousandths.present) {
      map['expected_warehouse_thousandths'] = Variable<int>(
        expectedWarehouseThousandths.value,
      );
    }
    if (expectedSalesThousandths.present) {
      map['expected_sales_thousandths'] = Variable<int>(
        expectedSalesThousandths.value,
      );
    }
    if (manualCountThousandths.present) {
      map['manual_count_thousandths'] = Variable<int>(
        manualCountThousandths.value,
      );
    }
    if (differenceThousandths.present) {
      map['difference_thousandths'] = Variable<int>(
        differenceThousandths.value,
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('categoryId: $categoryId, ')
          ..write('productId: $productId, ')
          ..write('variantId: $variantId, ')
          ..write('countTarget: $countTarget, ')
          ..write('scopeLabel: $scopeLabel, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('allowDecimals: $allowDecimals, ')
          ..write('entriesThousandths: $entriesThousandths, ')
          ..write('salesThousandths: $salesThousandths, ')
          ..write('otherOutThousandths: $otherOutThousandths, ')
          ..write(
            'expectedWarehouseThousandths: $expectedWarehouseThousandths, ',
          )
          ..write('expectedSalesThousandths: $expectedSalesThousandths, ')
          ..write('manualCountThousandths: $manualCountThousandths, ')
          ..write('differenceThousandths: $differenceThousandths, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    description,
    isActive,
    isSystem,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategoryData extends DataClass
    implements Insertable<ExpenseCategoryData> {
  final String id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;
  final bool isSystem;
  final DateTime createdAt;
  const ExpenseCategoryData({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.isActive,
    required this.isSystem,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['is_system'] = Variable<bool>(isSystem);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isActive: Value(isActive),
      isSystem: Value(isSystem),
      createdAt: Value(createdAt),
    );
  }

  factory ExpenseCategoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategoryData(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'isActive': serializer.toJson<bool>(isActive),
      'isSystem': serializer.toJson<bool>(isSystem),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExpenseCategoryData copyWith({
    String? id,
    String? code,
    String? name,
    Value<String?> description = const Value.absent(),
    bool? isActive,
    bool? isSystem,
    DateTime? createdAt,
  }) => ExpenseCategoryData(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    isActive: isActive ?? this.isActive,
    isSystem: isSystem ?? this.isSystem,
    createdAt: createdAt ?? this.createdAt,
  );
  ExpenseCategoryData copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategoryData(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoryData(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, name, description, isActive, isSystem, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategoryData &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.description == this.description &&
          other.isActive == this.isActive &&
          other.isSystem == this.isSystem &&
          other.createdAt == this.createdAt);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategoryData> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String?> description;
  final Value<bool> isActive;
  final Value<bool> isSystem;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    this.description = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isSystem = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<ExpenseCategoryData> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? description,
    Expression<bool>? isActive,
    Expression<bool>? isSystem,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (isActive != null) 'is_active': isActive,
      if (isSystem != null) 'is_system': isSystem,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String?>? description,
    Value<bool>? isActive,
    Value<bool>? isSystem,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('isActive: $isActive, ')
          ..write('isSystem: $isSystem, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses
    with TableInfo<$ExpensesTable, ExpenseData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: UuidV7.generate,
  );
  static const VerificationMeta _conceptMeta = const VerificationMeta(
    'concept',
  );
  @override
  late final GeneratedColumn<String> concept = GeneratedColumn<String>(
    'concept',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (id)',
    ),
  );
  static const VerificationMeta _servicePointIdMeta = const VerificationMeta(
    'servicePointId',
  );
  @override
  late final GeneratedColumn<String> servicePointId = GeneratedColumn<String>(
    'service_point_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES service_points (id)',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id)',
    ),
  );
  static const VerificationMeta _registeredByPersonIdMeta =
      const VerificationMeta('registeredByPersonId');
  @override
  late final GeneratedColumn<String> registeredByPersonId =
      GeneratedColumn<String>(
        'registered_by_person_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES people (id)',
        ),
      );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES work_sessions (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    concept,
    amountCents,
    categoryId,
    servicePointId,
    personId,
    registeredByPersonId,
    sessionId,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('concept')) {
      context.handle(
        _conceptMeta,
        concept.isAcceptableOrUnknown(data['concept']!, _conceptMeta),
      );
    } else if (isInserting) {
      context.missing(_conceptMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('service_point_id')) {
      context.handle(
        _servicePointIdMeta,
        servicePointId.isAcceptableOrUnknown(
          data['service_point_id']!,
          _servicePointIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_servicePointIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    }
    if (data.containsKey('registered_by_person_id')) {
      context.handle(
        _registeredByPersonIdMeta,
        registeredByPersonId.isAcceptableOrUnknown(
          data['registered_by_person_id']!,
          _registeredByPersonIdMeta,
        ),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      concept: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      servicePointId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_point_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      registeredByPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registered_by_person_id'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class ExpenseData extends DataClass implements Insertable<ExpenseData> {
  final String id;
  final String concept;
  final int amountCents;
  final String categoryId;
  final String servicePointId;
  final String? personId;
  final String? registeredByPersonId;
  final String? sessionId;
  final String? note;
  final DateTime createdAt;
  const ExpenseData({
    required this.id,
    required this.concept,
    required this.amountCents,
    required this.categoryId,
    required this.servicePointId,
    this.personId,
    this.registeredByPersonId,
    this.sessionId,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['concept'] = Variable<String>(concept);
    map['amount_cents'] = Variable<int>(amountCents);
    map['category_id'] = Variable<String>(categoryId);
    map['service_point_id'] = Variable<String>(servicePointId);
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    if (!nullToAbsent || registeredByPersonId != null) {
      map['registered_by_person_id'] = Variable<String>(registeredByPersonId);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      concept: Value(concept),
      amountCents: Value(amountCents),
      categoryId: Value(categoryId),
      servicePointId: Value(servicePointId),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      registeredByPersonId: registeredByPersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(registeredByPersonId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory ExpenseData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseData(
      id: serializer.fromJson<String>(json['id']),
      concept: serializer.fromJson<String>(json['concept']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      servicePointId: serializer.fromJson<String>(json['servicePointId']),
      personId: serializer.fromJson<String?>(json['personId']),
      registeredByPersonId: serializer.fromJson<String?>(
        json['registeredByPersonId'],
      ),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'concept': serializer.toJson<String>(concept),
      'amountCents': serializer.toJson<int>(amountCents),
      'categoryId': serializer.toJson<String>(categoryId),
      'servicePointId': serializer.toJson<String>(servicePointId),
      'personId': serializer.toJson<String?>(personId),
      'registeredByPersonId': serializer.toJson<String?>(registeredByPersonId),
      'sessionId': serializer.toJson<String?>(sessionId),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExpenseData copyWith({
    String? id,
    String? concept,
    int? amountCents,
    String? categoryId,
    String? servicePointId,
    Value<String?> personId = const Value.absent(),
    Value<String?> registeredByPersonId = const Value.absent(),
    Value<String?> sessionId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => ExpenseData(
    id: id ?? this.id,
    concept: concept ?? this.concept,
    amountCents: amountCents ?? this.amountCents,
    categoryId: categoryId ?? this.categoryId,
    servicePointId: servicePointId ?? this.servicePointId,
    personId: personId.present ? personId.value : this.personId,
    registeredByPersonId: registeredByPersonId.present
        ? registeredByPersonId.value
        : this.registeredByPersonId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  ExpenseData copyWithCompanion(ExpensesCompanion data) {
    return ExpenseData(
      id: data.id.present ? data.id.value : this.id,
      concept: data.concept.present ? data.concept.value : this.concept,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      servicePointId: data.servicePointId.present
          ? data.servicePointId.value
          : this.servicePointId,
      personId: data.personId.present ? data.personId.value : this.personId,
      registeredByPersonId: data.registeredByPersonId.present
          ? data.registeredByPersonId.value
          : this.registeredByPersonId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseData(')
          ..write('id: $id, ')
          ..write('concept: $concept, ')
          ..write('amountCents: $amountCents, ')
          ..write('categoryId: $categoryId, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('personId: $personId, ')
          ..write('registeredByPersonId: $registeredByPersonId, ')
          ..write('sessionId: $sessionId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    concept,
    amountCents,
    categoryId,
    servicePointId,
    personId,
    registeredByPersonId,
    sessionId,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseData &&
          other.id == this.id &&
          other.concept == this.concept &&
          other.amountCents == this.amountCents &&
          other.categoryId == this.categoryId &&
          other.servicePointId == this.servicePointId &&
          other.personId == this.personId &&
          other.registeredByPersonId == this.registeredByPersonId &&
          other.sessionId == this.sessionId &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class ExpensesCompanion extends UpdateCompanion<ExpenseData> {
  final Value<String> id;
  final Value<String> concept;
  final Value<int> amountCents;
  final Value<String> categoryId;
  final Value<String> servicePointId;
  final Value<String?> personId;
  final Value<String?> registeredByPersonId;
  final Value<String?> sessionId;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.concept = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.servicePointId = const Value.absent(),
    this.personId = const Value.absent(),
    this.registeredByPersonId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required String concept,
    required int amountCents,
    required String categoryId,
    required String servicePointId,
    this.personId = const Value.absent(),
    this.registeredByPersonId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : concept = Value(concept),
       amountCents = Value(amountCents),
       categoryId = Value(categoryId),
       servicePointId = Value(servicePointId),
       createdAt = Value(createdAt);
  static Insertable<ExpenseData> custom({
    Expression<String>? id,
    Expression<String>? concept,
    Expression<int>? amountCents,
    Expression<String>? categoryId,
    Expression<String>? servicePointId,
    Expression<String>? personId,
    Expression<String>? registeredByPersonId,
    Expression<String>? sessionId,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (concept != null) 'concept': concept,
      if (amountCents != null) 'amount_cents': amountCents,
      if (categoryId != null) 'category_id': categoryId,
      if (servicePointId != null) 'service_point_id': servicePointId,
      if (personId != null) 'person_id': personId,
      if (registeredByPersonId != null)
        'registered_by_person_id': registeredByPersonId,
      if (sessionId != null) 'session_id': sessionId,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? concept,
    Value<int>? amountCents,
    Value<String>? categoryId,
    Value<String>? servicePointId,
    Value<String?>? personId,
    Value<String?>? registeredByPersonId,
    Value<String?>? sessionId,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      concept: concept ?? this.concept,
      amountCents: amountCents ?? this.amountCents,
      categoryId: categoryId ?? this.categoryId,
      servicePointId: servicePointId ?? this.servicePointId,
      personId: personId ?? this.personId,
      registeredByPersonId: registeredByPersonId ?? this.registeredByPersonId,
      sessionId: sessionId ?? this.sessionId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (concept.present) {
      map['concept'] = Variable<String>(concept.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (servicePointId.present) {
      map['service_point_id'] = Variable<String>(servicePointId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (registeredByPersonId.present) {
      map['registered_by_person_id'] = Variable<String>(
        registeredByPersonId.value,
      );
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('concept: $concept, ')
          ..write('amountCents: $amountCents, ')
          ..write('categoryId: $categoryId, ')
          ..write('servicePointId: $servicePointId, ')
          ..write('personId: $personId, ')
          ..write('registeredByPersonId: $registeredByPersonId, ')
          ..write('sessionId: $sessionId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $PackagesTable packages = $PackagesTable(this);
  late final $ProductPackagesTable productPackages = $ProductPackagesTable(
    this,
  );
  late final $VariantAttributesTable variantAttributes =
      $VariantAttributesTable(this);
  late final $VariantAttributeValuesTable variantAttributeValues =
      $VariantAttributeValuesTable(this);
  late final $ProductVariantsTable productVariants = $ProductVariantsTable(
    this,
  );
  late final $ProductVariantValuesTable productVariantValues =
      $ProductVariantValuesTable(this);
  late final $ProductOptionalAttributesTable productOptionalAttributes =
      $ProductOptionalAttributesTable(this);
  late final $PeopleTable people = $PeopleTable(this);
  late final $ServicePointsTable servicePoints = $ServicePointsTable(this);
  late final $PointStocksTable pointStocks = $PointStocksTable(this);
  late final $WorkSessionsTable workSessions = $WorkSessionsTable(this);
  late final $WorkShiftsTable workShifts = $WorkShiftsTable(this);
  late final $MovementsTable movements = $MovementsTable(this);
  late final $ReconciliationSnapshotsTable reconciliationSnapshots =
      $ReconciliationSnapshotsTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final Index idxCategoriesActiveName = Index(
    'idx_categories_active_name',
    'CREATE INDEX idx_categories_active_name ON categories (is_active, name)',
  );
  late final Index idxProductsCategory = Index(
    'idx_products_category',
    'CREATE INDEX idx_products_category ON products (category_id)',
  );
  late final Index idxProductsActiveName = Index(
    'idx_products_active_name',
    'CREATE INDEX idx_products_active_name ON products (is_active, name)',
  );
  late final Index idxPackagesActiveName = Index(
    'idx_packages_active_name',
    'CREATE INDEX idx_packages_active_name ON packages (is_active, name)',
  );
  late final Index idxProductPackagesProduct = Index(
    'idx_product_packages_product',
    'CREATE INDEX idx_product_packages_product ON product_packages (product_id)',
  );
  late final Index idxProductPackagesPackage = Index(
    'idx_product_packages_package',
    'CREATE INDEX idx_product_packages_package ON product_packages (package_id)',
  );
  late final Index idxVariantAttributesActiveName = Index(
    'idx_variant_attributes_active_name',
    'CREATE INDEX idx_variant_attributes_active_name ON variant_attributes (is_active, name)',
  );
  late final Index idxVariantAttrValuesAttr = Index(
    'idx_variant_attr_values_attr',
    'CREATE INDEX idx_variant_attr_values_attr ON variant_attribute_values (attribute_id, is_active)',
  );
  late final Index idxProductVariantsProduct = Index(
    'idx_product_variants_product',
    'CREATE INDEX idx_product_variants_product ON product_variants (product_id)',
  );
  late final Index idxProductVariantValuesValue = Index(
    'idx_product_variant_values_value',
    'CREATE INDEX idx_product_variant_values_value ON product_variant_values (attribute_value_id)',
  );
  late final Index idxProductOptAttrsProduct = Index(
    'idx_product_opt_attrs_product',
    'CREATE INDEX idx_product_opt_attrs_product ON product_optional_attributes (product_id)',
  );
  late final Index idxPeopleActiveName = Index(
    'idx_people_active_name',
    'CREATE INDEX idx_people_active_name ON people (is_active, name)',
  );
  late final Index idxServicePointsStatusStart = Index(
    'idx_service_points_status_start',
    'CREATE INDEX idx_service_points_status_start ON service_points (status, start_date)',
  );
  late final Index idxPointStocksPointProduct = Index(
    'idx_point_stocks_point_product',
    'CREATE INDEX idx_point_stocks_point_product ON point_stocks (service_point_id, product_id)',
  );
  late final Index idxMovementsPointCreated = Index(
    'idx_movements_point_created',
    'CREATE INDEX idx_movements_point_created ON movements (service_point_id, created_at)',
  );
  late final Index idxMovementsPointSession = Index(
    'idx_movements_point_session',
    'CREATE INDEX idx_movements_point_session ON movements (service_point_id, session_id)',
  );
  late final Index idxMovementsPointProduct = Index(
    'idx_movements_point_product',
    'CREATE INDEX idx_movements_point_product ON movements (service_point_id, product_id)',
  );
  late final Index idxMovementsPointPerson = Index(
    'idx_movements_point_person',
    'CREATE INDEX idx_movements_point_person ON movements (service_point_id, person_id)',
  );
  late final Index idxMovementsSessionShift = Index(
    'idx_movements_session_shift',
    'CREATE INDEX idx_movements_session_shift ON movements (session_id, shift_id)',
  );
  late final Index idxMovementsVariant = Index(
    'idx_movements_variant',
    'CREATE INDEX idx_movements_variant ON movements (variant_id)',
  );
  late final Index idxReconciliationSnapshotsPointCreated = Index(
    'idx_reconciliation_snapshots_point_created',
    'CREATE INDEX idx_reconciliation_snapshots_point_created ON reconciliation_snapshots (service_point_id, created_at)',
  );
  late final Index idxReconciliationSnapshotsPointProduct = Index(
    'idx_reconciliation_snapshots_point_product',
    'CREATE INDEX idx_reconciliation_snapshots_point_product ON reconciliation_snapshots (service_point_id, product_id)',
  );
  late final Index idxWorkSessionsPointClosed = Index(
    'idx_work_sessions_point_closed',
    'CREATE INDEX idx_work_sessions_point_closed ON work_sessions (service_point_id, closed_at)',
  );
  late final Index idxWorkShiftsSessionClosed = Index(
    'idx_work_shifts_session_closed',
    'CREATE INDEX idx_work_shifts_session_closed ON work_shifts (session_id, closed_at)',
  );
  late final Index idxWorkShiftsPerson = Index(
    'idx_work_shifts_person',
    'CREATE INDEX idx_work_shifts_person ON work_shifts (person_id)',
  );
  late final Index idxExpenseCategoriesActiveName = Index(
    'idx_expense_categories_active_name',
    'CREATE INDEX idx_expense_categories_active_name ON expense_categories (is_active, name)',
  );
  late final Index idxExpensesPointCreated = Index(
    'idx_expenses_point_created',
    'CREATE INDEX idx_expenses_point_created ON expenses (service_point_id, created_at)',
  );
  late final Index idxExpensesPointCategory = Index(
    'idx_expenses_point_category',
    'CREATE INDEX idx_expenses_point_category ON expenses (service_point_id, category_id)',
  );
  late final Index idxExpensesPointSession = Index(
    'idx_expenses_point_session',
    'CREATE INDEX idx_expenses_point_session ON expenses (service_point_id, session_id)',
  );
  late final Index idxExpensesPointPerson = Index(
    'idx_expenses_point_person',
    'CREATE INDEX idx_expenses_point_person ON expenses (service_point_id, person_id)',
  );
  late final CatalogsDao catalogsDao = CatalogsDao(this as AppDatabase);
  late final VariantsDao variantsDao = VariantsDao(this as AppDatabase);
  late final ServicePointsDao servicePointsDao = ServicePointsDao(
    this as AppDatabase,
  );
  late final MovementsDao movementsDao = MovementsDao(this as AppDatabase);
  late final ReportsDao reportsDao = ReportsDao(this as AppDatabase);
  late final WorkSessionsDao workSessionsDao = WorkSessionsDao(
    this as AppDatabase,
  );
  late final ExpensesDao expensesDao = ExpensesDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    products,
    packages,
    productPackages,
    variantAttributes,
    variantAttributeValues,
    productVariants,
    productVariantValues,
    productOptionalAttributes,
    people,
    servicePoints,
    pointStocks,
    workSessions,
    workShifts,
    movements,
    reconciliationSnapshots,
    expenseCategories,
    expenses,
    idxCategoriesActiveName,
    idxProductsCategory,
    idxProductsActiveName,
    idxPackagesActiveName,
    idxProductPackagesProduct,
    idxProductPackagesPackage,
    idxVariantAttributesActiveName,
    idxVariantAttrValuesAttr,
    idxProductVariantsProduct,
    idxProductVariantValuesValue,
    idxProductOptAttrsProduct,
    idxPeopleActiveName,
    idxServicePointsStatusStart,
    idxPointStocksPointProduct,
    idxMovementsPointCreated,
    idxMovementsPointSession,
    idxMovementsPointProduct,
    idxMovementsPointPerson,
    idxMovementsSessionShift,
    idxMovementsVariant,
    idxReconciliationSnapshotsPointCreated,
    idxReconciliationSnapshotsPointProduct,
    idxWorkSessionsPointClosed,
    idxWorkShiftsSessionClosed,
    idxWorkShiftsPerson,
    idxExpenseCategoriesActiveName,
    idxExpensesPointCreated,
    idxExpensesPointCategory,
    idxExpensesPointSession,
    idxExpensesPointPerson,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_packages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'variant_attributes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('variant_attribute_values', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_variants', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_variants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_variant_values', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('product_optional_attributes', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'variant_attributes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('product_optional_attributes', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_variants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('point_stocks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'service_points',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('work_sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'work_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('work_shifts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'people',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('work_shifts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_variants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('movements', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'work_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('movements', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'work_shifts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('movements', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_variants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('reconciliation_snapshots', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'work_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expenses', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  required String code,
  required String name,
  Value<String?> description,
  Value<bool> isActive,
  Value<bool> isSystem,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> code,
  Value<String> name,
  Value<String?> description,
  Value<bool> isActive,
  Value<bool> isSystem,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, CategoryData> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductsTable, List<ProductData>>
  _productsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.products,
    aliasName: 'categories__id__products__category_id',
  );

  $$ProductsTableProcessedTableManager get productsRefs {
    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReconciliationSnapshotsTable,
    List<ReconciliationSnapshotData>
  >
  _reconciliationSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reconciliationSnapshots,
        aliasName: 'categories__id__reconciliation_snapshots__category_id',
      );

  $$ReconciliationSnapshotsTableProcessedTableManager
  get reconciliationSnapshotsRefs {
    final manager = $$ReconciliationSnapshotsTableTableManager(
      $_db,
      $_db.reconciliationSnapshots,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reconciliationSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productsRefs(
    Expression<bool> Function($$ProductsTableFilterComposer f) f,
  ) {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reconciliationSnapshotsRefs(
    Expression<bool> Function($$ReconciliationSnapshotsTableFilterComposer f) f,
  ) {
    final $$ReconciliationSnapshotsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableFilterComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  Expression<T> productsRefs<T extends Object>(
    Expression<T> Function($$ProductsTableAnnotationComposer a) f,
  ) {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reconciliationSnapshotsRefs<T extends Object>(
    Expression<T> Function($$ReconciliationSnapshotsTableAnnotationComposer a)
    f,
  ) {
    final $$ReconciliationSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryData,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryData, $$CategoriesTableReferences),
          CategoryData,
          PrefetchHooks Function({
            bool productsRefs,
            bool reconciliationSnapshotsRefs,
          })
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                code: code,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String code,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                code: code,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryData>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({productsRefs = false, reconciliationSnapshotsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productsRefs) db.products,
                    if (reconciliationSnapshotsRefs) db.reconciliationSnapshots,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productsRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryData,
                          $CategoriesTable,
                          ProductData,
                          $ProductsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._productsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).productsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (reconciliationSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryData,
                          $CategoriesTable,
                          ReconciliationSnapshotData,
                          $ReconciliationSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._reconciliationSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).reconciliationSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryData,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryData, $$CategoriesTableReferences),
      CategoryData,
      PrefetchHooks Function({
        bool productsRefs,
        bool reconciliationSnapshotsRefs,
      })
    >;
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  required String categoryId,
  required String sku,
  required String name,
  required String baseUnit,
  Value<bool> allowDecimals,
  Value<int?> salePriceCents,
  Value<bool> trackStockByVariant,
  Value<bool> isActive,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<String> categoryId,
  Value<String> sku,
  Value<String> name,
  Value<String> baseUnit,
  Value<bool> allowDecimals,
  Value<int?> salePriceCents,
  Value<bool> trackStockByVariant,
  Value<bool> isActive,
  Value<int> rowid,
});

final class $$ProductsTableReferences
    extends BaseReferences<_$AppDatabase, $ProductsTable, ProductData> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('products__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProductPackagesTable, List<ProductPackageData>>
  _productPackagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productPackages,
    aliasName: 'products__id__product_packages__product_id',
  );

  $$ProductPackagesTableProcessedTableManager get productPackagesRefs {
    final manager = $$ProductPackagesTableTableManager(
      $_db,
      $_db.productPackages,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productPackagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProductVariantsTable, List<ProductVariantData>>
  _productVariantsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productVariants,
    aliasName: 'products__id__product_variants__product_id',
  );

  $$ProductVariantsTableProcessedTableManager get productVariantsRefs {
    final manager = $$ProductVariantsTableTableManager(
      $_db,
      $_db.productVariants,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productVariantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductOptionalAttributesTable,
    List<ProductOptionalAttributeData>
  >
  _productOptionalAttributesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productOptionalAttributes,
        aliasName: 'products__id__product_optional_attributes__product_id',
      );

  $$ProductOptionalAttributesTableProcessedTableManager
  get productOptionalAttributesRefs {
    final manager = $$ProductOptionalAttributesTableTableManager(
      $_db,
      $_db.productOptionalAttributes,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productOptionalAttributesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PointStocksTable, List<PointStockData>>
  _pointStocksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pointStocks,
    aliasName: 'products__id__point_stocks__product_id',
  );

  $$PointStocksTableProcessedTableManager get pointStocksRefs {
    final manager = $$PointStocksTableTableManager(
      $_db,
      $_db.pointStocks,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pointStocksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovementsTable, List<MovementData>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'products__id__movements__product_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReconciliationSnapshotsTable,
    List<ReconciliationSnapshotData>
  >
  _reconciliationSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reconciliationSnapshots,
        aliasName: 'products__id__reconciliation_snapshots__product_id',
      );

  $$ReconciliationSnapshotsTableProcessedTableManager
  get reconciliationSnapshotsRefs {
    final manager = $$ReconciliationSnapshotsTableTableManager(
      $_db,
      $_db.reconciliationSnapshots,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reconciliationSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowDecimals => $composableBuilder(
    column: $table.allowDecimals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salePriceCents => $composableBuilder(
    column: $table.salePriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trackStockByVariant => $composableBuilder(
    column: $table.trackStockByVariant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> productPackagesRefs(
    Expression<bool> Function($$ProductPackagesTableFilterComposer f) f,
  ) {
    final $$ProductPackagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPackages,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPackagesTableFilterComposer(
            $db: $db,
            $table: $db.productPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productVariantsRefs(
    Expression<bool> Function($$ProductVariantsTableFilterComposer f) f,
  ) {
    final $$ProductVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableFilterComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productOptionalAttributesRefs(
    Expression<bool> Function($$ProductOptionalAttributesTableFilterComposer f)
    f,
  ) {
    final $$ProductOptionalAttributesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productOptionalAttributes,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductOptionalAttributesTableFilterComposer(
                $db: $db,
                $table: $db.productOptionalAttributes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> pointStocksRefs(
    Expression<bool> Function($$PointStocksTableFilterComposer f) f,
  ) {
    final $$PointStocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointStocks,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointStocksTableFilterComposer(
            $db: $db,
            $table: $db.pointStocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reconciliationSnapshotsRefs(
    Expression<bool> Function($$ReconciliationSnapshotsTableFilterComposer f) f,
  ) {
    final $$ReconciliationSnapshotsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableFilterComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowDecimals => $composableBuilder(
    column: $table.allowDecimals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salePriceCents => $composableBuilder(
    column: $table.salePriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trackStockByVariant => $composableBuilder(
    column: $table.trackStockByVariant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseUnit =>
      $composableBuilder(column: $table.baseUnit, builder: (column) => column);

  GeneratedColumn<bool> get allowDecimals => $composableBuilder(
    column: $table.allowDecimals,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salePriceCents => $composableBuilder(
    column: $table.salePriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get trackStockByVariant => $composableBuilder(
    column: $table.trackStockByVariant,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> productPackagesRefs<T extends Object>(
    Expression<T> Function($$ProductPackagesTableAnnotationComposer a) f,
  ) {
    final $$ProductPackagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPackages,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPackagesTableAnnotationComposer(
            $db: $db,
            $table: $db.productPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productVariantsRefs<T extends Object>(
    Expression<T> Function($$ProductVariantsTableAnnotationComposer a) f,
  ) {
    final $$ProductVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productOptionalAttributesRefs<T extends Object>(
    Expression<T> Function($$ProductOptionalAttributesTableAnnotationComposer a)
    f,
  ) {
    final $$ProductOptionalAttributesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productOptionalAttributes,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductOptionalAttributesTableAnnotationComposer(
                $db: $db,
                $table: $db.productOptionalAttributes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pointStocksRefs<T extends Object>(
    Expression<T> Function($$PointStocksTableAnnotationComposer a) f,
  ) {
    final $$PointStocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointStocks,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointStocksTableAnnotationComposer(
            $db: $db,
            $table: $db.pointStocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reconciliationSnapshotsRefs<T extends Object>(
    Expression<T> Function($$ReconciliationSnapshotsTableAnnotationComposer a)
    f,
  ) {
    final $$ReconciliationSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          ProductData,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (ProductData, $$ProductsTableReferences),
          ProductData,
          PrefetchHooks Function({
            bool categoryId,
            bool productPackagesRefs,
            bool productVariantsRefs,
            bool productOptionalAttributesRefs,
            bool pointStocksRefs,
            bool movementsRefs,
            bool reconciliationSnapshotsRefs,
          })
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> baseUnit = const Value.absent(),
                Value<bool> allowDecimals = const Value.absent(),
                Value<int?> salePriceCents = const Value.absent(),
                Value<bool> trackStockByVariant = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                categoryId: categoryId,
                sku: sku,
                name: name,
                baseUnit: baseUnit,
                allowDecimals: allowDecimals,
                salePriceCents: salePriceCents,
                trackStockByVariant: trackStockByVariant,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String categoryId,
                required String sku,
                required String name,
                required String baseUnit,
                Value<bool> allowDecimals = const Value.absent(),
                Value<int?> salePriceCents = const Value.absent(),
                Value<bool> trackStockByVariant = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                categoryId: categoryId,
                sku: sku,
                name: name,
                baseUnit: baseUnit,
                allowDecimals: allowDecimals,
                salePriceCents: salePriceCents,
                trackStockByVariant: trackStockByVariant,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, ProductData>(table),
                  $$ProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                productPackagesRefs = false,
                productVariantsRefs = false,
                productOptionalAttributesRefs = false,
                pointStocksRefs = false,
                movementsRefs = false,
                reconciliationSnapshotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productPackagesRefs) db.productPackages,
                    if (productVariantsRefs) db.productVariants,
                    if (productOptionalAttributesRefs)
                      db.productOptionalAttributes,
                    if (pointStocksRefs) db.pointStocks,
                    if (movementsRefs) db.movements,
                    if (reconciliationSnapshotsRefs) db.reconciliationSnapshots,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$ProductsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$ProductsTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productPackagesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductData,
                          $ProductsTable,
                          ProductPackageData,
                          $ProductPackagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productPackagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productPackagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                      if (productVariantsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductData,
                          $ProductsTable,
                          ProductVariantData,
                          $ProductVariantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productVariantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productVariantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                      if (productOptionalAttributesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductData,
                          $ProductsTable,
                          ProductOptionalAttributeData,
                          $ProductOptionalAttributesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productOptionalAttributesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productOptionalAttributesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                      if (pointStocksRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductData,
                          $ProductsTable,
                          PointStockData,
                          $PointStocksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._pointStocksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).pointStocksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductData,
                          $ProductsTable,
                          MovementData,
                          $MovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._movementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                      if (reconciliationSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductData,
                          $ProductsTable,
                          ReconciliationSnapshotData,
                          $ReconciliationSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._reconciliationSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).reconciliationSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      ProductData,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (ProductData, $$ProductsTableReferences),
      ProductData,
      PrefetchHooks Function({
        bool categoryId,
        bool productPackagesRefs,
        bool productVariantsRefs,
        bool productOptionalAttributesRefs,
        bool pointStocksRefs,
        bool movementsRefs,
        bool reconciliationSnapshotsRefs,
      })
    >;
typedef $$PackagesTableCreateCompanionBuilder = PackagesCompanion Function({
  Value<String> id,
  required String name,
  Value<String?> description,
  Value<bool> isActive,
  Value<bool> isSystem,
  Value<int> rowid,
});
typedef $$PackagesTableUpdateCompanionBuilder = PackagesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> description,
  Value<bool> isActive,
  Value<bool> isSystem,
  Value<int> rowid,
});

final class $$PackagesTableReferences
    extends BaseReferences<_$AppDatabase, $PackagesTable, PackageData> {
  $$PackagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductPackagesTable, List<ProductPackageData>>
  _productPackagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productPackages,
    aliasName: 'packages__id__product_packages__package_id',
  );

  $$ProductPackagesTableProcessedTableManager get productPackagesRefs {
    final manager = $$ProductPackagesTableTableManager(
      $_db,
      $_db.productPackages,
    ).filter((f) => f.packageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productPackagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PackagesTableFilterComposer
    extends Composer<_$AppDatabase, $PackagesTable> {
  $$PackagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productPackagesRefs(
    Expression<bool> Function($$ProductPackagesTableFilterComposer f) f,
  ) {
    final $$ProductPackagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPackagesTableFilterComposer(
            $db: $db,
            $table: $db.productPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PackagesTableOrderingComposer
    extends Composer<_$AppDatabase, $PackagesTable> {
  $$PackagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PackagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PackagesTable> {
  $$PackagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  Expression<T> productPackagesRefs<T extends Object>(
    Expression<T> Function($$ProductPackagesTableAnnotationComposer a) f,
  ) {
    final $$ProductPackagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPackages,
      getReferencedColumn: (t) => t.packageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPackagesTableAnnotationComposer(
            $db: $db,
            $table: $db.productPackages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PackagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PackagesTable,
          PackageData,
          $$PackagesTableFilterComposer,
          $$PackagesTableOrderingComposer,
          $$PackagesTableAnnotationComposer,
          $$PackagesTableCreateCompanionBuilder,
          $$PackagesTableUpdateCompanionBuilder,
          (PackageData, $$PackagesTableReferences),
          PackageData,
          PrefetchHooks Function({bool productPackagesRefs})
        > {
  $$PackagesTableTableManager(_$AppDatabase db, $PackagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PackagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PackagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PackagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PackagesCompanion(
                id: id,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PackagesCompanion.insert(
                id: id,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PackagesTable, PackageData>(table),
                  $$PackagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productPackagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (productPackagesRefs) db.productPackages,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productPackagesRefs)
                    await $_getPrefetchedDataByColumns<
                      PackageData,
                      $PackagesTable,
                      ProductPackageData,
                      $ProductPackagesTable
                    >(
                      currentTable: table,
                      referencedTable: $$PackagesTableReferences
                          ._productPackagesRefsTable(db),
                      managerFromTypedResult: (p0) => $$PackagesTableReferences(
                        db,
                        table,
                        p0,
                      ).productPackagesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'package_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PackagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PackagesTable,
      PackageData,
      $$PackagesTableFilterComposer,
      $$PackagesTableOrderingComposer,
      $$PackagesTableAnnotationComposer,
      $$PackagesTableCreateCompanionBuilder,
      $$PackagesTableUpdateCompanionBuilder,
      (PackageData, $$PackagesTableReferences),
      PackageData,
      PrefetchHooks Function({bool productPackagesRefs})
    >;
typedef $$ProductPackagesTableCreateCompanionBuilder =
    ProductPackagesCompanion Function({
      Value<String> id,
      required String productId,
      required String packageId,
      required int quantityPerPackageThousandths,
      Value<int> rowid,
    });
typedef $$ProductPackagesTableUpdateCompanionBuilder =
    ProductPackagesCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> packageId,
      Value<int> quantityPerPackageThousandths,
      Value<int> rowid,
    });

final class $$ProductPackagesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductPackagesTable,
          ProductPackageData
        > {
  $$ProductPackagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('product_packages__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PackagesTable _packageIdTable(_$AppDatabase db) =>
      db.packages.createAlias('product_packages__package_id__packages__id');

  $$PackagesTableProcessedTableManager get packageId {
    final $_column = $_itemColumn<String>('package_id')!;

    final manager = $$PackagesTableTableManager(
      $_db,
      $_db.packages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductPackagesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductPackagesTable> {
  $$ProductPackagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityPerPackageThousandths => $composableBuilder(
    column: $table.quantityPerPackageThousandths,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PackagesTableFilterComposer get packageId {
    final $$PackagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.packages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackagesTableFilterComposer(
            $db: $db,
            $table: $db.packages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPackagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductPackagesTable> {
  $$ProductPackagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityPerPackageThousandths => $composableBuilder(
    column: $table.quantityPerPackageThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PackagesTableOrderingComposer get packageId {
    final $$PackagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.packages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackagesTableOrderingComposer(
            $db: $db,
            $table: $db.packages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPackagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductPackagesTable> {
  $$ProductPackagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantityPerPackageThousandths => $composableBuilder(
    column: $table.quantityPerPackageThousandths,
    builder: (column) => column,
  );

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PackagesTableAnnotationComposer get packageId {
    final $$PackagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageId,
      referencedTable: $db.packages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PackagesTableAnnotationComposer(
            $db: $db,
            $table: $db.packages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPackagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductPackagesTable,
          ProductPackageData,
          $$ProductPackagesTableFilterComposer,
          $$ProductPackagesTableOrderingComposer,
          $$ProductPackagesTableAnnotationComposer,
          $$ProductPackagesTableCreateCompanionBuilder,
          $$ProductPackagesTableUpdateCompanionBuilder,
          (ProductPackageData, $$ProductPackagesTableReferences),
          ProductPackageData,
          PrefetchHooks Function({bool productId, bool packageId})
        > {
  $$ProductPackagesTableTableManager(
    _$AppDatabase db,
    $ProductPackagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductPackagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductPackagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductPackagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> packageId = const Value.absent(),
                Value<int> quantityPerPackageThousandths = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductPackagesCompanion(
                id: id,
                productId: productId,
                packageId: packageId,
                quantityPerPackageThousandths: quantityPerPackageThousandths,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String productId,
                required String packageId,
                required int quantityPerPackageThousandths,
                Value<int> rowid = const Value.absent(),
              }) => ProductPackagesCompanion.insert(
                id: id,
                productId: productId,
                packageId: packageId,
                quantityPerPackageThousandths: quantityPerPackageThousandths,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductPackagesTable, ProductPackageData>(table),
                  $$ProductPackagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false, packageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productId,
                        referencedTable: $$ProductPackagesTableReferences
                            ._productIdTable(db),
                        referencedColumn: $$ProductPackagesTableReferences
                            ._productIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (packageId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.packageId,
                        referencedTable: $$ProductPackagesTableReferences
                            ._packageIdTable(db),
                        referencedColumn: $$ProductPackagesTableReferences
                            ._packageIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProductPackagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductPackagesTable,
      ProductPackageData,
      $$ProductPackagesTableFilterComposer,
      $$ProductPackagesTableOrderingComposer,
      $$ProductPackagesTableAnnotationComposer,
      $$ProductPackagesTableCreateCompanionBuilder,
      $$ProductPackagesTableUpdateCompanionBuilder,
      (ProductPackageData, $$ProductPackagesTableReferences),
      ProductPackageData,
      PrefetchHooks Function({bool productId, bool packageId})
    >;
typedef $$VariantAttributesTableCreateCompanionBuilder =
    VariantAttributesCompanion Function({
      Value<String> id,
      required String name,
      Value<String?> description,
      Value<bool> isActive,
      Value<bool> isSystem,
      Value<int> rowid,
    });
typedef $$VariantAttributesTableUpdateCompanionBuilder =
    VariantAttributesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<bool> isActive,
      Value<bool> isSystem,
      Value<int> rowid,
    });

final class $$VariantAttributesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VariantAttributesTable,
          VariantAttributeData
        > {
  $$VariantAttributesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $VariantAttributeValuesTable,
    List<VariantAttributeValueData>
  >
  _variantAttributeValuesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.variantAttributeValues,
        aliasName:
            'variant_attributes__id__variant_attribute_values__attribute_id',
      );

  $$VariantAttributeValuesTableProcessedTableManager
  get variantAttributeValuesRefs {
    final manager = $$VariantAttributeValuesTableTableManager(
      $_db,
      $_db.variantAttributeValues,
    ).filter((f) => f.attributeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _variantAttributeValuesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductOptionalAttributesTable,
    List<ProductOptionalAttributeData>
  >
  _productOptionalAttributesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productOptionalAttributes,
        aliasName:
            'variant_attributes__id__product_optional_attributes__attribute_id',
      );

  $$ProductOptionalAttributesTableProcessedTableManager
  get productOptionalAttributesRefs {
    final manager = $$ProductOptionalAttributesTableTableManager(
      $_db,
      $_db.productOptionalAttributes,
    ).filter((f) => f.attributeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productOptionalAttributesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VariantAttributesTableFilterComposer
    extends Composer<_$AppDatabase, $VariantAttributesTable> {
  $$VariantAttributesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> variantAttributeValuesRefs(
    Expression<bool> Function($$VariantAttributeValuesTableFilterComposer f) f,
  ) {
    final $$VariantAttributeValuesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.variantAttributeValues,
          getReferencedColumn: (t) => t.attributeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VariantAttributeValuesTableFilterComposer(
                $db: $db,
                $table: $db.variantAttributeValues,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> productOptionalAttributesRefs(
    Expression<bool> Function($$ProductOptionalAttributesTableFilterComposer f)
    f,
  ) {
    final $$ProductOptionalAttributesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productOptionalAttributes,
          getReferencedColumn: (t) => t.attributeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductOptionalAttributesTableFilterComposer(
                $db: $db,
                $table: $db.productOptionalAttributes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VariantAttributesTableOrderingComposer
    extends Composer<_$AppDatabase, $VariantAttributesTable> {
  $$VariantAttributesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VariantAttributesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VariantAttributesTable> {
  $$VariantAttributesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  Expression<T> variantAttributeValuesRefs<T extends Object>(
    Expression<T> Function($$VariantAttributeValuesTableAnnotationComposer a) f,
  ) {
    final $$VariantAttributeValuesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.variantAttributeValues,
          getReferencedColumn: (t) => t.attributeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VariantAttributeValuesTableAnnotationComposer(
                $db: $db,
                $table: $db.variantAttributeValues,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> productOptionalAttributesRefs<T extends Object>(
    Expression<T> Function($$ProductOptionalAttributesTableAnnotationComposer a)
    f,
  ) {
    final $$ProductOptionalAttributesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productOptionalAttributes,
          getReferencedColumn: (t) => t.attributeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductOptionalAttributesTableAnnotationComposer(
                $db: $db,
                $table: $db.productOptionalAttributes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VariantAttributesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VariantAttributesTable,
          VariantAttributeData,
          $$VariantAttributesTableFilterComposer,
          $$VariantAttributesTableOrderingComposer,
          $$VariantAttributesTableAnnotationComposer,
          $$VariantAttributesTableCreateCompanionBuilder,
          $$VariantAttributesTableUpdateCompanionBuilder,
          (VariantAttributeData, $$VariantAttributesTableReferences),
          VariantAttributeData,
          PrefetchHooks Function({
            bool variantAttributeValuesRefs,
            bool productOptionalAttributesRefs,
          })
        > {
  $$VariantAttributesTableTableManager(
    _$AppDatabase db,
    $VariantAttributesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VariantAttributesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VariantAttributesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VariantAttributesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantAttributesCompanion(
                id: id,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantAttributesCompanion.insert(
                id: id,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VariantAttributesTable, VariantAttributeData>(
                    table,
                  ),
                  $$VariantAttributesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                variantAttributeValuesRefs = false,
                productOptionalAttributesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (variantAttributeValuesRefs) db.variantAttributeValues,
                    if (productOptionalAttributesRefs)
                      db.productOptionalAttributes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (variantAttributeValuesRefs)
                        await $_getPrefetchedDataByColumns<
                          VariantAttributeData,
                          $VariantAttributesTable,
                          VariantAttributeValueData,
                          $VariantAttributeValuesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VariantAttributesTableReferences
                              ._variantAttributeValuesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VariantAttributesTableReferences(
                                db,
                                table,
                                p0,
                              ).variantAttributeValuesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'attribute_id',
                          typedResults: items,
                        ),
                      if (productOptionalAttributesRefs)
                        await $_getPrefetchedDataByColumns<
                          VariantAttributeData,
                          $VariantAttributesTable,
                          ProductOptionalAttributeData,
                          $ProductOptionalAttributesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VariantAttributesTableReferences
                              ._productOptionalAttributesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VariantAttributesTableReferences(
                                db,
                                table,
                                p0,
                              ).productOptionalAttributesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'attribute_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VariantAttributesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VariantAttributesTable,
      VariantAttributeData,
      $$VariantAttributesTableFilterComposer,
      $$VariantAttributesTableOrderingComposer,
      $$VariantAttributesTableAnnotationComposer,
      $$VariantAttributesTableCreateCompanionBuilder,
      $$VariantAttributesTableUpdateCompanionBuilder,
      (VariantAttributeData, $$VariantAttributesTableReferences),
      VariantAttributeData,
      PrefetchHooks Function({
        bool variantAttributeValuesRefs,
        bool productOptionalAttributesRefs,
      })
    >;
typedef $$VariantAttributeValuesTableCreateCompanionBuilder =
    VariantAttributeValuesCompanion Function({
      Value<String> id,
      required String attributeId,
      required String name,
      Value<bool> isActive,
      Value<bool> isSystem,
      Value<int> rowid,
    });
typedef $$VariantAttributeValuesTableUpdateCompanionBuilder =
    VariantAttributeValuesCompanion Function({
      Value<String> id,
      Value<String> attributeId,
      Value<String> name,
      Value<bool> isActive,
      Value<bool> isSystem,
      Value<int> rowid,
    });

final class $$VariantAttributeValuesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VariantAttributeValuesTable,
          VariantAttributeValueData
        > {
  $$VariantAttributeValuesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VariantAttributesTable _attributeIdTable(_$AppDatabase db) =>
      db.variantAttributes.createAlias(
        'variant_attribute_values__attribute_id__variant_attributes__id',
      );

  $$VariantAttributesTableProcessedTableManager get attributeId {
    final $_column = $_itemColumn<String>('attribute_id')!;

    final manager = $$VariantAttributesTableTableManager(
      $_db,
      $_db.variantAttributes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attributeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ProductVariantValuesTable,
    List<ProductVariantValueData>
  >
  _productVariantValuesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productVariantValues,
        aliasName: 'variant_attribute_values__id__product_variant_values__attribute_value_id',
      );

  $$ProductVariantValuesTableProcessedTableManager
  get productVariantValuesRefs {
    final manager =
        $$ProductVariantValuesTableTableManager(
          $_db,
          $_db.productVariantValues,
        ).filter(
          (f) => f.attributeValueId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _productVariantValuesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VariantAttributeValuesTableFilterComposer
    extends Composer<_$AppDatabase, $VariantAttributeValuesTable> {
  $$VariantAttributeValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  $$VariantAttributesTableFilterComposer get attributeId {
    final $$VariantAttributesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attributeId,
      referencedTable: $db.variantAttributes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantAttributesTableFilterComposer(
            $db: $db,
            $table: $db.variantAttributes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> productVariantValuesRefs(
    Expression<bool> Function($$ProductVariantValuesTableFilterComposer f) f,
  ) {
    final $$ProductVariantValuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariantValues,
      getReferencedColumn: (t) => t.attributeValueId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantValuesTableFilterComposer(
            $db: $db,
            $table: $db.productVariantValues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VariantAttributeValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $VariantAttributeValuesTable> {
  $$VariantAttributeValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );

  $$VariantAttributesTableOrderingComposer get attributeId {
    final $$VariantAttributesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attributeId,
      referencedTable: $db.variantAttributes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantAttributesTableOrderingComposer(
            $db: $db,
            $table: $db.variantAttributes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VariantAttributeValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VariantAttributeValuesTable> {
  $$VariantAttributeValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  $$VariantAttributesTableAnnotationComposer get attributeId {
    final $$VariantAttributesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.attributeId,
          referencedTable: $db.variantAttributes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VariantAttributesTableAnnotationComposer(
                $db: $db,
                $table: $db.variantAttributes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> productVariantValuesRefs<T extends Object>(
    Expression<T> Function($$ProductVariantValuesTableAnnotationComposer a) f,
  ) {
    final $$ProductVariantValuesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productVariantValues,
          getReferencedColumn: (t) => t.attributeValueId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductVariantValuesTableAnnotationComposer(
                $db: $db,
                $table: $db.productVariantValues,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VariantAttributeValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VariantAttributeValuesTable,
          VariantAttributeValueData,
          $$VariantAttributeValuesTableFilterComposer,
          $$VariantAttributeValuesTableOrderingComposer,
          $$VariantAttributeValuesTableAnnotationComposer,
          $$VariantAttributeValuesTableCreateCompanionBuilder,
          $$VariantAttributeValuesTableUpdateCompanionBuilder,
          (VariantAttributeValueData, $$VariantAttributeValuesTableReferences),
          VariantAttributeValueData,
          PrefetchHooks Function({
            bool attributeId,
            bool productVariantValuesRefs,
          })
        > {
  $$VariantAttributeValuesTableTableManager(
    _$AppDatabase db,
    $VariantAttributeValuesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VariantAttributeValuesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$VariantAttributeValuesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VariantAttributeValuesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> attributeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantAttributeValuesCompanion(
                id: id,
                attributeId: attributeId,
                name: name,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String attributeId,
                required String name,
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantAttributeValuesCompanion.insert(
                id: id,
                attributeId: attributeId,
                name: name,
                isActive: isActive,
                isSystem: isSystem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $VariantAttributeValuesTable,
                    VariantAttributeValueData
                  >(table),
                  $$VariantAttributeValuesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({attributeId = false, productVariantValuesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productVariantValuesRefs) db.productVariantValues,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (attributeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.attributeId,
                            referencedTable:
                                $$VariantAttributeValuesTableReferences
                                    ._attributeIdTable(db),
                            referencedColumn:
                                $$VariantAttributeValuesTableReferences
                                    ._attributeIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productVariantValuesRefs)
                        await $_getPrefetchedDataByColumns<
                          VariantAttributeValueData,
                          $VariantAttributeValuesTable,
                          ProductVariantValueData,
                          $ProductVariantValuesTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$VariantAttributeValuesTableReferences
                                  ._productVariantValuesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VariantAttributeValuesTableReferences(
                                db,
                                table,
                                p0,
                              ).productVariantValuesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'attribute_value_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VariantAttributeValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VariantAttributeValuesTable,
      VariantAttributeValueData,
      $$VariantAttributeValuesTableFilterComposer,
      $$VariantAttributeValuesTableOrderingComposer,
      $$VariantAttributeValuesTableAnnotationComposer,
      $$VariantAttributeValuesTableCreateCompanionBuilder,
      $$VariantAttributeValuesTableUpdateCompanionBuilder,
      (VariantAttributeValueData, $$VariantAttributeValuesTableReferences),
      VariantAttributeValueData,
      PrefetchHooks Function({bool attributeId, bool productVariantValuesRefs})
    >;
typedef $$ProductVariantsTableCreateCompanionBuilder =
    ProductVariantsCompanion Function({
      Value<String> id,
      required String productId,
      required String sku,
      required String label,
      Value<int?> salePriceCents,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$ProductVariantsTableUpdateCompanionBuilder =
    ProductVariantsCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> sku,
      Value<String> label,
      Value<int?> salePriceCents,
      Value<bool> isActive,
      Value<int> rowid,
    });

final class $$ProductVariantsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductVariantsTable,
          ProductVariantData
        > {
  $$ProductVariantsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('product_variants__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ProductVariantValuesTable,
    List<ProductVariantValueData>
  >
  _productVariantValuesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productVariantValues,
        aliasName:
            'product_variants__id__product_variant_values__product_variant_id',
      );

  $$ProductVariantValuesTableProcessedTableManager
  get productVariantValuesRefs {
    final manager =
        $$ProductVariantValuesTableTableManager(
          $_db,
          $_db.productVariantValues,
        ).filter(
          (f) => f.productVariantId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _productVariantValuesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PointStocksTable, List<PointStockData>>
  _pointStocksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pointStocks,
    aliasName: 'product_variants__id__point_stocks__variant_id',
  );

  $$PointStocksTableProcessedTableManager get pointStocksRefs {
    final manager = $$PointStocksTableTableManager(
      $_db,
      $_db.pointStocks,
    ).filter((f) => f.variantId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pointStocksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovementsTable, List<MovementData>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'product_variants__id__movements__variant_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.variantId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReconciliationSnapshotsTable,
    List<ReconciliationSnapshotData>
  >
  _reconciliationSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reconciliationSnapshots,
        aliasName: 'product_variants__id__reconciliation_snapshots__variant_id',
      );

  $$ReconciliationSnapshotsTableProcessedTableManager
  get reconciliationSnapshotsRefs {
    final manager = $$ReconciliationSnapshotsTableTableManager(
      $_db,
      $_db.reconciliationSnapshots,
    ).filter((f) => f.variantId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reconciliationSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductVariantsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductVariantsTable> {
  $$ProductVariantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salePriceCents => $composableBuilder(
    column: $table.salePriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> productVariantValuesRefs(
    Expression<bool> Function($$ProductVariantValuesTableFilterComposer f) f,
  ) {
    final $$ProductVariantValuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariantValues,
      getReferencedColumn: (t) => t.productVariantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantValuesTableFilterComposer(
            $db: $db,
            $table: $db.productVariantValues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pointStocksRefs(
    Expression<bool> Function($$PointStocksTableFilterComposer f) f,
  ) {
    final $$PointStocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointStocks,
      getReferencedColumn: (t) => t.variantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointStocksTableFilterComposer(
            $db: $db,
            $table: $db.pointStocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.variantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reconciliationSnapshotsRefs(
    Expression<bool> Function($$ReconciliationSnapshotsTableFilterComposer f) f,
  ) {
    final $$ReconciliationSnapshotsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.variantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableFilterComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductVariantsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductVariantsTable> {
  $$ProductVariantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salePriceCents => $composableBuilder(
    column: $table.salePriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductVariantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductVariantsTable> {
  $$ProductVariantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get salePriceCents => $composableBuilder(
    column: $table.salePriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> productVariantValuesRefs<T extends Object>(
    Expression<T> Function($$ProductVariantValuesTableAnnotationComposer a) f,
  ) {
    final $$ProductVariantValuesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productVariantValues,
          getReferencedColumn: (t) => t.productVariantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductVariantValuesTableAnnotationComposer(
                $db: $db,
                $table: $db.productVariantValues,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pointStocksRefs<T extends Object>(
    Expression<T> Function($$PointStocksTableAnnotationComposer a) f,
  ) {
    final $$PointStocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointStocks,
      getReferencedColumn: (t) => t.variantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointStocksTableAnnotationComposer(
            $db: $db,
            $table: $db.pointStocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.variantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reconciliationSnapshotsRefs<T extends Object>(
    Expression<T> Function($$ReconciliationSnapshotsTableAnnotationComposer a)
    f,
  ) {
    final $$ReconciliationSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.variantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductVariantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductVariantsTable,
          ProductVariantData,
          $$ProductVariantsTableFilterComposer,
          $$ProductVariantsTableOrderingComposer,
          $$ProductVariantsTableAnnotationComposer,
          $$ProductVariantsTableCreateCompanionBuilder,
          $$ProductVariantsTableUpdateCompanionBuilder,
          (ProductVariantData, $$ProductVariantsTableReferences),
          ProductVariantData,
          PrefetchHooks Function({
            bool productId,
            bool productVariantValuesRefs,
            bool pointStocksRefs,
            bool movementsRefs,
            bool reconciliationSnapshotsRefs,
          })
        > {
  $$ProductVariantsTableTableManager(
    _$AppDatabase db,
    $ProductVariantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductVariantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductVariantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductVariantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int?> salePriceCents = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantsCompanion(
                id: id,
                productId: productId,
                sku: sku,
                label: label,
                salePriceCents: salePriceCents,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String productId,
                required String sku,
                required String label,
                Value<int?> salePriceCents = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantsCompanion.insert(
                id: id,
                productId: productId,
                sku: sku,
                label: label,
                salePriceCents: salePriceCents,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductVariantsTable, ProductVariantData>(table),
                  $$ProductVariantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productId = false,
                productVariantValuesRefs = false,
                pointStocksRefs = false,
                movementsRefs = false,
                reconciliationSnapshotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productVariantValuesRefs) db.productVariantValues,
                    if (pointStocksRefs) db.pointStocks,
                    if (movementsRefs) db.movements,
                    if (reconciliationSnapshotsRefs) db.reconciliationSnapshots,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $$ProductVariantsTableReferences
                                ._productIdTable(db),
                            referencedColumn: $$ProductVariantsTableReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productVariantValuesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductVariantData,
                          $ProductVariantsTable,
                          ProductVariantValueData,
                          $ProductVariantValuesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductVariantsTableReferences
                              ._productVariantValuesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductVariantsTableReferences(
                                db,
                                table,
                                p0,
                              ).productVariantValuesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_variant_id',
                          typedResults: items,
                        ),
                      if (pointStocksRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductVariantData,
                          $ProductVariantsTable,
                          PointStockData,
                          $PointStocksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductVariantsTableReferences
                              ._pointStocksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductVariantsTableReferences(
                                db,
                                table,
                                p0,
                              ).pointStocksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'variant_id',
                          typedResults: items,
                        ),
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductVariantData,
                          $ProductVariantsTable,
                          MovementData,
                          $MovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductVariantsTableReferences
                              ._movementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductVariantsTableReferences(
                                db,
                                table,
                                p0,
                              ).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'variant_id',
                          typedResults: items,
                        ),
                      if (reconciliationSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductVariantData,
                          $ProductVariantsTable,
                          ReconciliationSnapshotData,
                          $ReconciliationSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductVariantsTableReferences
                              ._reconciliationSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductVariantsTableReferences(
                                db,
                                table,
                                p0,
                              ).reconciliationSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'variant_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductVariantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductVariantsTable,
      ProductVariantData,
      $$ProductVariantsTableFilterComposer,
      $$ProductVariantsTableOrderingComposer,
      $$ProductVariantsTableAnnotationComposer,
      $$ProductVariantsTableCreateCompanionBuilder,
      $$ProductVariantsTableUpdateCompanionBuilder,
      (ProductVariantData, $$ProductVariantsTableReferences),
      ProductVariantData,
      PrefetchHooks Function({
        bool productId,
        bool productVariantValuesRefs,
        bool pointStocksRefs,
        bool movementsRefs,
        bool reconciliationSnapshotsRefs,
      })
    >;
typedef $$ProductVariantValuesTableCreateCompanionBuilder =
    ProductVariantValuesCompanion Function({
      Value<String> id,
      required String productVariantId,
      required String attributeValueId,
      Value<int> rowid,
    });
typedef $$ProductVariantValuesTableUpdateCompanionBuilder =
    ProductVariantValuesCompanion Function({
      Value<String> id,
      Value<String> productVariantId,
      Value<String> attributeValueId,
      Value<int> rowid,
    });

final class $$ProductVariantValuesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductVariantValuesTable,
          ProductVariantValueData
        > {
  $$ProductVariantValuesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductVariantsTable _productVariantIdTable(_$AppDatabase db) =>
      db.productVariants.createAlias(
        'product_variant_values__product_variant_id__product_variants__id',
      );

  $$ProductVariantsTableProcessedTableManager get productVariantId {
    final $_column = $_itemColumn<String>('product_variant_id')!;

    final manager = $$ProductVariantsTableTableManager(
      $_db,
      $_db.productVariants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productVariantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VariantAttributeValuesTable _attributeValueIdTable(
    _$AppDatabase db,
  ) => db.variantAttributeValues.createAlias(
    'product_variant_values__attribute_value_id__variant_attribute_values__id',
  );

  $$VariantAttributeValuesTableProcessedTableManager get attributeValueId {
    final $_column = $_itemColumn<String>('attribute_value_id')!;

    final manager = $$VariantAttributeValuesTableTableManager(
      $_db,
      $_db.variantAttributeValues,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attributeValueIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductVariantValuesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductVariantValuesTable> {
  $$ProductVariantValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductVariantsTableFilterComposer get productVariantId {
    final $$ProductVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productVariantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableFilterComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VariantAttributeValuesTableFilterComposer get attributeValueId {
    final $$VariantAttributeValuesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.attributeValueId,
          referencedTable: $db.variantAttributeValues,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VariantAttributeValuesTableFilterComposer(
                $db: $db,
                $table: $db.variantAttributeValues,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ProductVariantValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductVariantValuesTable> {
  $$ProductVariantValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductVariantsTableOrderingComposer get productVariantId {
    final $$ProductVariantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productVariantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableOrderingComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VariantAttributeValuesTableOrderingComposer get attributeValueId {
    final $$VariantAttributeValuesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.attributeValueId,
          referencedTable: $db.variantAttributeValues,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VariantAttributeValuesTableOrderingComposer(
                $db: $db,
                $table: $db.variantAttributeValues,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ProductVariantValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductVariantValuesTable> {
  $$ProductVariantValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  $$ProductVariantsTableAnnotationComposer get productVariantId {
    final $$ProductVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productVariantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VariantAttributeValuesTableAnnotationComposer get attributeValueId {
    final $$VariantAttributeValuesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.attributeValueId,
          referencedTable: $db.variantAttributeValues,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VariantAttributeValuesTableAnnotationComposer(
                $db: $db,
                $table: $db.variantAttributeValues,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ProductVariantValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductVariantValuesTable,
          ProductVariantValueData,
          $$ProductVariantValuesTableFilterComposer,
          $$ProductVariantValuesTableOrderingComposer,
          $$ProductVariantValuesTableAnnotationComposer,
          $$ProductVariantValuesTableCreateCompanionBuilder,
          $$ProductVariantValuesTableUpdateCompanionBuilder,
          (ProductVariantValueData, $$ProductVariantValuesTableReferences),
          ProductVariantValueData,
          PrefetchHooks Function({bool productVariantId, bool attributeValueId})
        > {
  $$ProductVariantValuesTableTableManager(
    _$AppDatabase db,
    $ProductVariantValuesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductVariantValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductVariantValuesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductVariantValuesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productVariantId = const Value.absent(),
                Value<String> attributeValueId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantValuesCompanion(
                id: id,
                productVariantId: productVariantId,
                attributeValueId: attributeValueId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String productVariantId,
                required String attributeValueId,
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantValuesCompanion.insert(
                id: id,
                productVariantId: productVariantId,
                attributeValueId: attributeValueId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ProductVariantValuesTable,
                    ProductVariantValueData
                  >(table),
                  $$ProductVariantValuesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({productVariantId = false, attributeValueId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productVariantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productVariantId,
                            referencedTable:
                                $$ProductVariantValuesTableReferences
                                    ._productVariantIdTable(db),
                            referencedColumn:
                                $$ProductVariantValuesTableReferences
                                    ._productVariantIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (attributeValueId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.attributeValueId,
                            referencedTable:
                                $$ProductVariantValuesTableReferences
                                    ._attributeValueIdTable(db),
                            referencedColumn:
                                $$ProductVariantValuesTableReferences
                                    ._attributeValueIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ProductVariantValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductVariantValuesTable,
      ProductVariantValueData,
      $$ProductVariantValuesTableFilterComposer,
      $$ProductVariantValuesTableOrderingComposer,
      $$ProductVariantValuesTableAnnotationComposer,
      $$ProductVariantValuesTableCreateCompanionBuilder,
      $$ProductVariantValuesTableUpdateCompanionBuilder,
      (ProductVariantValueData, $$ProductVariantValuesTableReferences),
      ProductVariantValueData,
      PrefetchHooks Function({bool productVariantId, bool attributeValueId})
    >;
typedef $$ProductOptionalAttributesTableCreateCompanionBuilder =
    ProductOptionalAttributesCompanion Function({
      Value<String> id,
      required String productId,
      required String attributeId,
      Value<int> rowid,
    });
typedef $$ProductOptionalAttributesTableUpdateCompanionBuilder =
    ProductOptionalAttributesCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> attributeId,
      Value<int> rowid,
    });

final class $$ProductOptionalAttributesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductOptionalAttributesTable,
          ProductOptionalAttributeData
        > {
  $$ProductOptionalAttributesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) => db.products
      .createAlias('product_optional_attributes__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VariantAttributesTable _attributeIdTable(_$AppDatabase db) =>
      db.variantAttributes.createAlias(
        'product_optional_attributes__attribute_id__variant_attributes__id',
      );

  $$VariantAttributesTableProcessedTableManager get attributeId {
    final $_column = $_itemColumn<String>('attribute_id')!;

    final manager = $$VariantAttributesTableTableManager(
      $_db,
      $_db.variantAttributes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attributeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductOptionalAttributesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductOptionalAttributesTable> {
  $$ProductOptionalAttributesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VariantAttributesTableFilterComposer get attributeId {
    final $$VariantAttributesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attributeId,
      referencedTable: $db.variantAttributes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantAttributesTableFilterComposer(
            $db: $db,
            $table: $db.variantAttributes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductOptionalAttributesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductOptionalAttributesTable> {
  $$ProductOptionalAttributesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VariantAttributesTableOrderingComposer get attributeId {
    final $$VariantAttributesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attributeId,
      referencedTable: $db.variantAttributes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantAttributesTableOrderingComposer(
            $db: $db,
            $table: $db.variantAttributes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductOptionalAttributesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductOptionalAttributesTable> {
  $$ProductOptionalAttributesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VariantAttributesTableAnnotationComposer get attributeId {
    final $$VariantAttributesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.attributeId,
          referencedTable: $db.variantAttributes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VariantAttributesTableAnnotationComposer(
                $db: $db,
                $table: $db.variantAttributes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ProductOptionalAttributesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductOptionalAttributesTable,
          ProductOptionalAttributeData,
          $$ProductOptionalAttributesTableFilterComposer,
          $$ProductOptionalAttributesTableOrderingComposer,
          $$ProductOptionalAttributesTableAnnotationComposer,
          $$ProductOptionalAttributesTableCreateCompanionBuilder,
          $$ProductOptionalAttributesTableUpdateCompanionBuilder,
          (
            ProductOptionalAttributeData,
            $$ProductOptionalAttributesTableReferences,
          ),
          ProductOptionalAttributeData,
          PrefetchHooks Function({bool productId, bool attributeId})
        > {
  $$ProductOptionalAttributesTableTableManager(
    _$AppDatabase db,
    $ProductOptionalAttributesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductOptionalAttributesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProductOptionalAttributesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductOptionalAttributesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> attributeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductOptionalAttributesCompanion(
                id: id,
                productId: productId,
                attributeId: attributeId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String productId,
                required String attributeId,
                Value<int> rowid = const Value.absent(),
              }) => ProductOptionalAttributesCompanion.insert(
                id: id,
                productId: productId,
                attributeId: attributeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ProductOptionalAttributesTable,
                    ProductOptionalAttributeData
                  >(table),
                  $$ProductOptionalAttributesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false, attributeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productId,
                        referencedTable:
                            $$ProductOptionalAttributesTableReferences
                                ._productIdTable(db),
                        referencedColumn:
                            $$ProductOptionalAttributesTableReferences
                                ._productIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (attributeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.attributeId,
                        referencedTable:
                            $$ProductOptionalAttributesTableReferences
                                ._attributeIdTable(db),
                        referencedColumn:
                            $$ProductOptionalAttributesTableReferences
                                ._attributeIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProductOptionalAttributesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductOptionalAttributesTable,
      ProductOptionalAttributeData,
      $$ProductOptionalAttributesTableFilterComposer,
      $$ProductOptionalAttributesTableOrderingComposer,
      $$ProductOptionalAttributesTableAnnotationComposer,
      $$ProductOptionalAttributesTableCreateCompanionBuilder,
      $$ProductOptionalAttributesTableUpdateCompanionBuilder,
      (
        ProductOptionalAttributeData,
        $$ProductOptionalAttributesTableReferences,
      ),
      ProductOptionalAttributeData,
      PrefetchHooks Function({bool productId, bool attributeId})
    >;
typedef $$PeopleTableCreateCompanionBuilder = PeopleCompanion Function({
  Value<String> id,
  required String name,
  Value<String?> alias,
  Value<bool> canAttend,
  Value<bool> isActive,
  Value<int> rowid,
});
typedef $$PeopleTableUpdateCompanionBuilder = PeopleCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> alias,
  Value<bool> canAttend,
  Value<bool> isActive,
  Value<int> rowid,
});

final class $$PeopleTableReferences
    extends BaseReferences<_$AppDatabase, $PeopleTable, PersonData> {
  $$PeopleTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WorkShiftsTable, List<WorkShiftData>>
  _workShiftsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workShifts,
    aliasName: 'people__id__work_shifts__person_id',
  );

  $$WorkShiftsTableProcessedTableManager get workShiftsRefs {
    final manager = $$WorkShiftsTableTableManager(
      $_db,
      $_db.workShifts,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workShiftsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovementsTable, List<MovementData>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'people__id__movements__person_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<ExpenseData>>
  _expensesSpenderTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'people__id__expenses__person_id',
  );

  $$ExpensesTableProcessedTableManager get expensesSpender {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesSpenderTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<ExpenseData>>
  _expensesRegisteredByTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'people__id__expenses__registered_by_person_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRegisteredBy {
    final manager = $$ExpensesTableTableManager($_db, $_db.expenses).filter(
      (f) => f.registeredByPersonId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(
      _expensesRegisteredByTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PeopleTableFilterComposer
    extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canAttend => $composableBuilder(
    column: $table.canAttend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workShiftsRefs(
    Expression<bool> Function($$WorkShiftsTableFilterComposer f) f,
  ) {
    final $$WorkShiftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workShifts,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkShiftsTableFilterComposer(
            $db: $db,
            $table: $db.workShifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesSpender(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRegisteredBy(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.registeredByPersonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeopleTableOrderingComposer
    extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canAttend => $composableBuilder(
    column: $table.canAttend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeopleTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeopleTable> {
  $$PeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<bool> get canAttend =>
      $composableBuilder(column: $table.canAttend, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  Expression<T> workShiftsRefs<T extends Object>(
    Expression<T> Function($$WorkShiftsTableAnnotationComposer a) f,
  ) {
    final $$WorkShiftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workShifts,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkShiftsTableAnnotationComposer(
            $db: $db,
            $table: $db.workShifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesSpender<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRegisteredBy<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.registeredByPersonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeopleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeopleTable,
          PersonData,
          $$PeopleTableFilterComposer,
          $$PeopleTableOrderingComposer,
          $$PeopleTableAnnotationComposer,
          $$PeopleTableCreateCompanionBuilder,
          $$PeopleTableUpdateCompanionBuilder,
          (PersonData, $$PeopleTableReferences),
          PersonData,
          PrefetchHooks Function({
            bool workShiftsRefs,
            bool movementsRefs,
            bool expensesSpender,
            bool expensesRegisteredBy,
          })
        > {
  $$PeopleTableTableManager(_$AppDatabase db, $PeopleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                Value<bool> canAttend = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion(
                id: id,
                name: name,
                alias: alias,
                canAttend: canAttend,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String name,
                Value<String?> alias = const Value.absent(),
                Value<bool> canAttend = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion.insert(
                id: id,
                name: name,
                alias: alias,
                canAttend: canAttend,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeopleTable, PersonData>(table),
                  $$PeopleTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                workShiftsRefs = false,
                movementsRefs = false,
                expensesSpender = false,
                expensesRegisteredBy = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workShiftsRefs) db.workShifts,
                    if (movementsRefs) db.movements,
                    if (expensesSpender) db.expenses,
                    if (expensesRegisteredBy) db.expenses,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workShiftsRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonData,
                          $PeopleTable,
                          WorkShiftData,
                          $WorkShiftsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._workShiftsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).workShiftsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonData,
                          $PeopleTable,
                          MovementData,
                          $MovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._movementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (expensesSpender)
                        await $_getPrefetchedDataByColumns<
                          PersonData,
                          $PeopleTable,
                          ExpenseData,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._expensesSpenderTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesSpender,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (expensesRegisteredBy)
                        await $_getPrefetchedDataByColumns<
                          PersonData,
                          $PeopleTable,
                          ExpenseData,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._expensesRegisteredByTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRegisteredBy,
                          currentColumn: 'id',
                          referencedColumn: 'registered_by_person_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeopleTable,
      PersonData,
      $$PeopleTableFilterComposer,
      $$PeopleTableOrderingComposer,
      $$PeopleTableAnnotationComposer,
      $$PeopleTableCreateCompanionBuilder,
      $$PeopleTableUpdateCompanionBuilder,
      (PersonData, $$PeopleTableReferences),
      PersonData,
      PrefetchHooks Function({
        bool workShiftsRefs,
        bool movementsRefs,
        bool expensesSpender,
        bool expensesRegisteredBy,
      })
    >;
typedef $$ServicePointsTableCreateCompanionBuilder =
    ServicePointsCompanion Function({
      Value<String> id,
      required String name,
      required DateTime startDate,
      Value<DateTime?> endDate,
      required String status,
      Value<String> timezone,
      Value<String?> originPointId,
      Value<int> rowid,
    });
typedef $$ServicePointsTableUpdateCompanionBuilder =
    ServicePointsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<String> status,
      Value<String> timezone,
      Value<String?> originPointId,
      Value<int> rowid,
    });

final class $$ServicePointsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ServicePointsTable, ServicePointData> {
  $$ServicePointsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ServicePointsTable _originPointIdTable(_$AppDatabase db) => db
      .servicePoints
      .createAlias('service_points__origin_point_id__service_points__id');

  $$ServicePointsTableProcessedTableManager? get originPointId {
    final $_column = $_itemColumn<String>('origin_point_id');
    if ($_column == null) return null;
    final manager = $$ServicePointsTableTableManager(
      $_db,
      $_db.servicePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_originPointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PointStocksTable, List<PointStockData>>
  _pointStocksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pointStocks,
    aliasName: 'service_points__id__point_stocks__service_point_id',
  );

  $$PointStocksTableProcessedTableManager get pointStocksRefs {
    final manager = $$PointStocksTableTableManager(
      $_db,
      $_db.pointStocks,
    ).filter((f) => f.servicePointId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pointStocksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkSessionsTable, List<WorkSessionData>>
  _workSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workSessions,
    aliasName: 'service_points__id__work_sessions__service_point_id',
  );

  $$WorkSessionsTableProcessedTableManager get workSessionsRefs {
    final manager = $$WorkSessionsTableTableManager(
      $_db,
      $_db.workSessions,
    ).filter((f) => f.servicePointId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovementsTable, List<MovementData>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'service_points__id__movements__service_point_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.servicePointId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReconciliationSnapshotsTable,
    List<ReconciliationSnapshotData>
  >
  _reconciliationSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reconciliationSnapshots,
        aliasName:
            'service_points__id__reconciliation_snapshots__service_point_id',
      );

  $$ReconciliationSnapshotsTableProcessedTableManager
  get reconciliationSnapshotsRefs {
    final manager = $$ReconciliationSnapshotsTableTableManager(
      $_db,
      $_db.reconciliationSnapshots,
    ).filter((f) => f.servicePointId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reconciliationSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<ExpenseData>>
  _expensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'service_points__id__expenses__service_point_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.servicePointId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ServicePointsTableFilterComposer
    extends Composer<_$AppDatabase, $ServicePointsTable> {
  $$ServicePointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  $$ServicePointsTableFilterComposer get originPointId {
    final $$ServicePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.originPointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableFilterComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pointStocksRefs(
    Expression<bool> Function($$PointStocksTableFilterComposer f) f,
  ) {
    final $$PointStocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointStocks,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointStocksTableFilterComposer(
            $db: $db,
            $table: $db.pointStocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workSessionsRefs(
    Expression<bool> Function($$WorkSessionsTableFilterComposer f) f,
  ) {
    final $$WorkSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reconciliationSnapshotsRefs(
    Expression<bool> Function($$ReconciliationSnapshotsTableFilterComposer f) f,
  ) {
    final $$ReconciliationSnapshotsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.servicePointId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableFilterComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServicePointsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServicePointsTable> {
  $$ServicePointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServicePointsTableOrderingComposer get originPointId {
    final $$ServicePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.originPointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableOrderingComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServicePointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServicePointsTable> {
  $$ServicePointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  $$ServicePointsTableAnnotationComposer get originPointId {
    final $$ServicePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.originPointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pointStocksRefs<T extends Object>(
    Expression<T> Function($$PointStocksTableAnnotationComposer a) f,
  ) {
    final $$PointStocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pointStocks,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PointStocksTableAnnotationComposer(
            $db: $db,
            $table: $db.pointStocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workSessionsRefs<T extends Object>(
    Expression<T> Function($$WorkSessionsTableAnnotationComposer a) f,
  ) {
    final $$WorkSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reconciliationSnapshotsRefs<T extends Object>(
    Expression<T> Function($$ReconciliationSnapshotsTableAnnotationComposer a)
    f,
  ) {
    final $$ReconciliationSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reconciliationSnapshots,
          getReferencedColumn: (t) => t.servicePointId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReconciliationSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.reconciliationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.servicePointId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServicePointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServicePointsTable,
          ServicePointData,
          $$ServicePointsTableFilterComposer,
          $$ServicePointsTableOrderingComposer,
          $$ServicePointsTableAnnotationComposer,
          $$ServicePointsTableCreateCompanionBuilder,
          $$ServicePointsTableUpdateCompanionBuilder,
          (ServicePointData, $$ServicePointsTableReferences),
          ServicePointData,
          PrefetchHooks Function({
            bool originPointId,
            bool pointStocksRefs,
            bool workSessionsRefs,
            bool movementsRefs,
            bool reconciliationSnapshotsRefs,
            bool expensesRefs,
          })
        > {
  $$ServicePointsTableTableManager(_$AppDatabase db, $ServicePointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServicePointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServicePointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServicePointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String?> originPointId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServicePointsCompanion(
                id: id,
                name: name,
                startDate: startDate,
                endDate: endDate,
                status: status,
                timezone: timezone,
                originPointId: originPointId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String name,
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                required String status,
                Value<String> timezone = const Value.absent(),
                Value<String?> originPointId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServicePointsCompanion.insert(
                id: id,
                name: name,
                startDate: startDate,
                endDate: endDate,
                status: status,
                timezone: timezone,
                originPointId: originPointId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServicePointsTable, ServicePointData>(table),
                  $$ServicePointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                originPointId = false,
                pointStocksRefs = false,
                workSessionsRefs = false,
                movementsRefs = false,
                reconciliationSnapshotsRefs = false,
                expensesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pointStocksRefs) db.pointStocks,
                    if (workSessionsRefs) db.workSessions,
                    if (movementsRefs) db.movements,
                    if (reconciliationSnapshotsRefs) db.reconciliationSnapshots,
                    if (expensesRefs) db.expenses,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (originPointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.originPointId,
                            referencedTable: $$ServicePointsTableReferences
                                ._originPointIdTable(db),
                            referencedColumn: $$ServicePointsTableReferences
                                ._originPointIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pointStocksRefs)
                        await $_getPrefetchedDataByColumns<
                          ServicePointData,
                          $ServicePointsTable,
                          PointStockData,
                          $PointStocksTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServicePointsTableReferences
                              ._pointStocksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServicePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).pointStocksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'service_point_id',
                          typedResults: items,
                        ),
                      if (workSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ServicePointData,
                          $ServicePointsTable,
                          WorkSessionData,
                          $WorkSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServicePointsTableReferences
                              ._workSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServicePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).workSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'service_point_id',
                          typedResults: items,
                        ),
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          ServicePointData,
                          $ServicePointsTable,
                          MovementData,
                          $MovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServicePointsTableReferences
                              ._movementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServicePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'service_point_id',
                          typedResults: items,
                        ),
                      if (reconciliationSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          ServicePointData,
                          $ServicePointsTable,
                          ReconciliationSnapshotData,
                          $ReconciliationSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServicePointsTableReferences
                              ._reconciliationSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServicePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).reconciliationSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'service_point_id',
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          ServicePointData,
                          $ServicePointsTable,
                          ExpenseData,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServicePointsTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServicePointsTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'service_point_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ServicePointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServicePointsTable,
      ServicePointData,
      $$ServicePointsTableFilterComposer,
      $$ServicePointsTableOrderingComposer,
      $$ServicePointsTableAnnotationComposer,
      $$ServicePointsTableCreateCompanionBuilder,
      $$ServicePointsTableUpdateCompanionBuilder,
      (ServicePointData, $$ServicePointsTableReferences),
      ServicePointData,
      PrefetchHooks Function({
        bool originPointId,
        bool pointStocksRefs,
        bool workSessionsRefs,
        bool movementsRefs,
        bool reconciliationSnapshotsRefs,
        bool expensesRefs,
      })
    >;
typedef $$PointStocksTableCreateCompanionBuilder =
    PointStocksCompanion Function({
      Value<String> id,
      required String servicePointId,
      required String productId,
      Value<String?> variantId,
      Value<int> warehouseStockThousandths,
      Value<int> salesStockThousandths,
      Value<int> rowid,
    });
typedef $$PointStocksTableUpdateCompanionBuilder =
    PointStocksCompanion Function({
      Value<String> id,
      Value<String> servicePointId,
      Value<String> productId,
      Value<String?> variantId,
      Value<int> warehouseStockThousandths,
      Value<int> salesStockThousandths,
      Value<int> rowid,
    });

final class $$PointStocksTableReferences
    extends BaseReferences<_$AppDatabase, $PointStocksTable, PointStockData> {
  $$PointStocksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServicePointsTable _servicePointIdTable(_$AppDatabase db) => db
      .servicePoints
      .createAlias('point_stocks__service_point_id__service_points__id');

  $$ServicePointsTableProcessedTableManager get servicePointId {
    final $_column = $_itemColumn<String>('service_point_id')!;

    final manager = $$ServicePointsTableTableManager(
      $_db,
      $_db.servicePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_servicePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('point_stocks__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductVariantsTable _variantIdTable(_$AppDatabase db) => db
      .productVariants
      .createAlias('point_stocks__variant_id__product_variants__id');

  $$ProductVariantsTableProcessedTableManager? get variantId {
    final $_column = $_itemColumn<String>('variant_id');
    if ($_column == null) return null;
    final manager = $$ProductVariantsTableTableManager(
      $_db,
      $_db.productVariants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_variantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PointStocksTableFilterComposer
    extends Composer<_$AppDatabase, $PointStocksTable> {
  $$PointStocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warehouseStockThousandths => $composableBuilder(
    column: $table.warehouseStockThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salesStockThousandths => $composableBuilder(
    column: $table.salesStockThousandths,
    builder: (column) => ColumnFilters(column),
  );

  $$ServicePointsTableFilterComposer get servicePointId {
    final $$ServicePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableFilterComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableFilterComposer get variantId {
    final $$ProductVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableFilterComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PointStocksTableOrderingComposer
    extends Composer<_$AppDatabase, $PointStocksTable> {
  $$PointStocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warehouseStockThousandths => $composableBuilder(
    column: $table.warehouseStockThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salesStockThousandths => $composableBuilder(
    column: $table.salesStockThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServicePointsTableOrderingComposer get servicePointId {
    final $$ServicePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableOrderingComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableOrderingComposer get variantId {
    final $$ProductVariantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableOrderingComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PointStocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PointStocksTable> {
  $$PointStocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get warehouseStockThousandths => $composableBuilder(
    column: $table.warehouseStockThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salesStockThousandths => $composableBuilder(
    column: $table.salesStockThousandths,
    builder: (column) => column,
  );

  $$ServicePointsTableAnnotationComposer get servicePointId {
    final $$ServicePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableAnnotationComposer get variantId {
    final $$ProductVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PointStocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PointStocksTable,
          PointStockData,
          $$PointStocksTableFilterComposer,
          $$PointStocksTableOrderingComposer,
          $$PointStocksTableAnnotationComposer,
          $$PointStocksTableCreateCompanionBuilder,
          $$PointStocksTableUpdateCompanionBuilder,
          (PointStockData, $$PointStocksTableReferences),
          PointStockData,
          PrefetchHooks Function({
            bool servicePointId,
            bool productId,
            bool variantId,
          })
        > {
  $$PointStocksTableTableManager(_$AppDatabase db, $PointStocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PointStocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PointStocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PointStocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> servicePointId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String?> variantId = const Value.absent(),
                Value<int> warehouseStockThousandths = const Value.absent(),
                Value<int> salesStockThousandths = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PointStocksCompanion(
                id: id,
                servicePointId: servicePointId,
                productId: productId,
                variantId: variantId,
                warehouseStockThousandths: warehouseStockThousandths,
                salesStockThousandths: salesStockThousandths,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String servicePointId,
                required String productId,
                Value<String?> variantId = const Value.absent(),
                Value<int> warehouseStockThousandths = const Value.absent(),
                Value<int> salesStockThousandths = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PointStocksCompanion.insert(
                id: id,
                servicePointId: servicePointId,
                productId: productId,
                variantId: variantId,
                warehouseStockThousandths: warehouseStockThousandths,
                salesStockThousandths: salesStockThousandths,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PointStocksTable, PointStockData>(table),
                  $$PointStocksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({servicePointId = false, productId = false, variantId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (servicePointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.servicePointId,
                            referencedTable: $$PointStocksTableReferences
                                ._servicePointIdTable(db),
                            referencedColumn: $$PointStocksTableReferences
                                ._servicePointIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $$PointStocksTableReferences
                                ._productIdTable(db),
                            referencedColumn: $$PointStocksTableReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (variantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.variantId,
                            referencedTable: $$PointStocksTableReferences
                                ._variantIdTable(db),
                            referencedColumn: $$PointStocksTableReferences
                                ._variantIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PointStocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PointStocksTable,
      PointStockData,
      $$PointStocksTableFilterComposer,
      $$PointStocksTableOrderingComposer,
      $$PointStocksTableAnnotationComposer,
      $$PointStocksTableCreateCompanionBuilder,
      $$PointStocksTableUpdateCompanionBuilder,
      (PointStockData, $$PointStocksTableReferences),
      PointStockData,
      PrefetchHooks Function({
        bool servicePointId,
        bool productId,
        bool variantId,
      })
    >;
typedef $$WorkSessionsTableCreateCompanionBuilder =
    WorkSessionsCompanion Function({
      Value<String> id,
      required String servicePointId,
      Value<String?> description,
      required DateTime openedAt,
      Value<DateTime?> closedAt,
      Value<int> rowid,
    });
typedef $$WorkSessionsTableUpdateCompanionBuilder =
    WorkSessionsCompanion Function({
      Value<String> id,
      Value<String> servicePointId,
      Value<String?> description,
      Value<DateTime> openedAt,
      Value<DateTime?> closedAt,
      Value<int> rowid,
    });

final class $$WorkSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkSessionsTable, WorkSessionData> {
  $$WorkSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServicePointsTable _servicePointIdTable(_$AppDatabase db) => db
      .servicePoints
      .createAlias('work_sessions__service_point_id__service_points__id');

  $$ServicePointsTableProcessedTableManager get servicePointId {
    final $_column = $_itemColumn<String>('service_point_id')!;

    final manager = $$ServicePointsTableTableManager(
      $_db,
      $_db.servicePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_servicePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$WorkShiftsTable, List<WorkShiftData>>
  _workShiftsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workShifts,
    aliasName: 'work_sessions__id__work_shifts__session_id',
  );

  $$WorkShiftsTableProcessedTableManager get workShiftsRefs {
    final manager = $$WorkShiftsTableTableManager(
      $_db,
      $_db.workShifts,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workShiftsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovementsTable, List<MovementData>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'work_sessions__id__movements__session_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<ExpenseData>>
  _expensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'work_sessions__id__expenses__session_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkSessionsTable> {
  $$WorkSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ServicePointsTableFilterComposer get servicePointId {
    final $$ServicePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableFilterComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> workShiftsRefs(
    Expression<bool> Function($$WorkShiftsTableFilterComposer f) f,
  ) {
    final $$WorkShiftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workShifts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkShiftsTableFilterComposer(
            $db: $db,
            $table: $db.workShifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkSessionsTable> {
  $$WorkSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServicePointsTableOrderingComposer get servicePointId {
    final $$ServicePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableOrderingComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkSessionsTable> {
  $$WorkSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  $$ServicePointsTableAnnotationComposer get servicePointId {
    final $$ServicePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> workShiftsRefs<T extends Object>(
    Expression<T> Function($$WorkShiftsTableAnnotationComposer a) f,
  ) {
    final $$WorkShiftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workShifts,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkShiftsTableAnnotationComposer(
            $db: $db,
            $table: $db.workShifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkSessionsTable,
          WorkSessionData,
          $$WorkSessionsTableFilterComposer,
          $$WorkSessionsTableOrderingComposer,
          $$WorkSessionsTableAnnotationComposer,
          $$WorkSessionsTableCreateCompanionBuilder,
          $$WorkSessionsTableUpdateCompanionBuilder,
          (WorkSessionData, $$WorkSessionsTableReferences),
          WorkSessionData,
          PrefetchHooks Function({
            bool servicePointId,
            bool workShiftsRefs,
            bool movementsRefs,
            bool expensesRefs,
          })
        > {
  $$WorkSessionsTableTableManager(_$AppDatabase db, $WorkSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> servicePointId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkSessionsCompanion(
                id: id,
                servicePointId: servicePointId,
                description: description,
                openedAt: openedAt,
                closedAt: closedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String servicePointId,
                Value<String?> description = const Value.absent(),
                required DateTime openedAt,
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkSessionsCompanion.insert(
                id: id,
                servicePointId: servicePointId,
                description: description,
                openedAt: openedAt,
                closedAt: closedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkSessionsTable, WorkSessionData>(table),
                  $$WorkSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                servicePointId = false,
                workShiftsRefs = false,
                movementsRefs = false,
                expensesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workShiftsRefs) db.workShifts,
                    if (movementsRefs) db.movements,
                    if (expensesRefs) db.expenses,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (servicePointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.servicePointId,
                            referencedTable: $$WorkSessionsTableReferences
                                ._servicePointIdTable(db),
                            referencedColumn: $$WorkSessionsTableReferences
                                ._servicePointIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workShiftsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkSessionData,
                          $WorkSessionsTable,
                          WorkShiftData,
                          $WorkShiftsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkSessionsTableReferences
                              ._workShiftsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).workShiftsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkSessionData,
                          $WorkSessionsTable,
                          MovementData,
                          $MovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkSessionsTableReferences
                              ._movementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkSessionData,
                          $WorkSessionsTable,
                          ExpenseData,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkSessionsTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkSessionsTable,
      WorkSessionData,
      $$WorkSessionsTableFilterComposer,
      $$WorkSessionsTableOrderingComposer,
      $$WorkSessionsTableAnnotationComposer,
      $$WorkSessionsTableCreateCompanionBuilder,
      $$WorkSessionsTableUpdateCompanionBuilder,
      (WorkSessionData, $$WorkSessionsTableReferences),
      WorkSessionData,
      PrefetchHooks Function({
        bool servicePointId,
        bool workShiftsRefs,
        bool movementsRefs,
        bool expensesRefs,
      })
    >;
typedef $$WorkShiftsTableCreateCompanionBuilder = WorkShiftsCompanion Function({
  Value<String> id,
  required String sessionId,
  Value<String?> personId,
  Value<String?> label,
  required DateTime openedAt,
  Value<DateTime?> closedAt,
  Value<int> rowid,
});
typedef $$WorkShiftsTableUpdateCompanionBuilder = WorkShiftsCompanion Function({
  Value<String> id,
  Value<String> sessionId,
  Value<String?> personId,
  Value<String?> label,
  Value<DateTime> openedAt,
  Value<DateTime?> closedAt,
  Value<int> rowid,
});

final class $$WorkShiftsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkShiftsTable, WorkShiftData> {
  $$WorkShiftsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.workSessions.createAlias('work_shifts__session_id__work_sessions__id');

  $$WorkSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkSessionsTableTableManager(
      $_db,
      $_db.workSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PeopleTable _personIdTable(_$AppDatabase db) =>
      db.people.createAlias('work_shifts__person_id__people__id');

  $$PeopleTableProcessedTableManager? get personId {
    final $_column = $_itemColumn<String>('person_id');
    if ($_column == null) return null;
    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MovementsTable, List<MovementData>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'work_shifts__id__movements__shift_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.shiftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkShiftsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkShiftsTable> {
  $$WorkShiftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkSessionsTableFilterComposer get sessionId {
    final $$WorkSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.shiftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkShiftsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkShiftsTable> {
  $$WorkShiftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkSessionsTableOrderingComposer get sessionId {
    final $$WorkSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkShiftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkShiftsTable> {
  $$WorkShiftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  $$WorkSessionsTableAnnotationComposer get sessionId {
    final $$WorkSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.shiftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkShiftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkShiftsTable,
          WorkShiftData,
          $$WorkShiftsTableFilterComposer,
          $$WorkShiftsTableOrderingComposer,
          $$WorkShiftsTableAnnotationComposer,
          $$WorkShiftsTableCreateCompanionBuilder,
          $$WorkShiftsTableUpdateCompanionBuilder,
          (WorkShiftData, $$WorkShiftsTableReferences),
          WorkShiftData,
          PrefetchHooks Function({
            bool sessionId,
            bool personId,
            bool movementsRefs,
          })
        > {
  $$WorkShiftsTableTableManager(_$AppDatabase db, $WorkShiftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkShiftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkShiftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkShiftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkShiftsCompanion(
                id: id,
                sessionId: sessionId,
                personId: personId,
                label: label,
                openedAt: openedAt,
                closedAt: closedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String sessionId,
                Value<String?> personId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                required DateTime openedAt,
                Value<DateTime?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkShiftsCompanion.insert(
                id: id,
                sessionId: sessionId,
                personId: personId,
                label: label,
                openedAt: openedAt,
                closedAt: closedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkShiftsTable, WorkShiftData>(table),
                  $$WorkShiftsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sessionId = false, personId = false, movementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (movementsRefs) db.movements],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$WorkShiftsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$WorkShiftsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (personId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personId,
                            referencedTable: $$WorkShiftsTableReferences
                                ._personIdTable(db),
                            referencedColumn: $$WorkShiftsTableReferences
                                ._personIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movementsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkShiftData,
                          $WorkShiftsTable,
                          MovementData,
                          $MovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkShiftsTableReferences
                              ._movementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkShiftsTableReferences(
                                db,
                                table,
                                p0,
                              ).movementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'shift_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkShiftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkShiftsTable,
      WorkShiftData,
      $$WorkShiftsTableFilterComposer,
      $$WorkShiftsTableOrderingComposer,
      $$WorkShiftsTableAnnotationComposer,
      $$WorkShiftsTableCreateCompanionBuilder,
      $$WorkShiftsTableUpdateCompanionBuilder,
      (WorkShiftData, $$WorkShiftsTableReferences),
      WorkShiftData,
      PrefetchHooks Function({
        bool sessionId,
        bool personId,
        bool movementsRefs,
      })
    >;
typedef $$MovementsTableCreateCompanionBuilder = MovementsCompanion Function({
  Value<String> id,
  required String servicePointId,
  required String productId,
  Value<String?> variantId,
  Value<String?> variantLabel,
  Value<String?> personId,
  Value<String?> sessionId,
  Value<String?> shiftId,
  required String type,
  required String zone,
  required int quantityThousandths,
  Value<bool> isPositive,
  Value<int?> totalCostCents,
  Value<String?> note,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$MovementsTableUpdateCompanionBuilder = MovementsCompanion Function({
  Value<String> id,
  Value<String> servicePointId,
  Value<String> productId,
  Value<String?> variantId,
  Value<String?> variantLabel,
  Value<String?> personId,
  Value<String?> sessionId,
  Value<String?> shiftId,
  Value<String> type,
  Value<String> zone,
  Value<int> quantityThousandths,
  Value<bool> isPositive,
  Value<int?> totalCostCents,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$MovementsTableReferences
    extends BaseReferences<_$AppDatabase, $MovementsTable, MovementData> {
  $$MovementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServicePointsTable _servicePointIdTable(_$AppDatabase db) => db
      .servicePoints
      .createAlias('movements__service_point_id__service_points__id');

  $$ServicePointsTableProcessedTableManager get servicePointId {
    final $_column = $_itemColumn<String>('service_point_id')!;

    final manager = $$ServicePointsTableTableManager(
      $_db,
      $_db.servicePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_servicePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('movements__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductVariantsTable _variantIdTable(_$AppDatabase db) => db
      .productVariants
      .createAlias('movements__variant_id__product_variants__id');

  $$ProductVariantsTableProcessedTableManager? get variantId {
    final $_column = $_itemColumn<String>('variant_id');
    if ($_column == null) return null;
    final manager = $$ProductVariantsTableTableManager(
      $_db,
      $_db.productVariants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_variantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PeopleTable _personIdTable(_$AppDatabase db) =>
      db.people.createAlias('movements__person_id__people__id');

  $$PeopleTableProcessedTableManager? get personId {
    final $_column = $_itemColumn<String>('person_id');
    if ($_column == null) return null;
    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.workSessions.createAlias('movements__session_id__work_sessions__id');

  $$WorkSessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<String>('session_id');
    if ($_column == null) return null;
    final manager = $$WorkSessionsTableTableManager(
      $_db,
      $_db.workSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkShiftsTable _shiftIdTable(_$AppDatabase db) =>
      db.workShifts.createAlias('movements__shift_id__work_shifts__id');

  $$WorkShiftsTableProcessedTableManager? get shiftId {
    final $_column = $_itemColumn<String>('shift_id');
    if ($_column == null) return null;
    final manager = $$WorkShiftsTableTableManager(
      $_db,
      $_db.workShifts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shiftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovementsTableFilterComposer
    extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantLabel => $composableBuilder(
    column: $table.variantLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityThousandths => $composableBuilder(
    column: $table.quantityThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPositive => $composableBuilder(
    column: $table.isPositive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCostCents => $composableBuilder(
    column: $table.totalCostCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ServicePointsTableFilterComposer get servicePointId {
    final $$ServicePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableFilterComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableFilterComposer get variantId {
    final $$ProductVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableFilterComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkSessionsTableFilterComposer get sessionId {
    final $$WorkSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkShiftsTableFilterComposer get shiftId {
    final $$WorkShiftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shiftId,
      referencedTable: $db.workShifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkShiftsTableFilterComposer(
            $db: $db,
            $table: $db.workShifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantLabel => $composableBuilder(
    column: $table.variantLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityThousandths => $composableBuilder(
    column: $table.quantityThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPositive => $composableBuilder(
    column: $table.isPositive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCostCents => $composableBuilder(
    column: $table.totalCostCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServicePointsTableOrderingComposer get servicePointId {
    final $$ServicePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableOrderingComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableOrderingComposer get variantId {
    final $$ProductVariantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableOrderingComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkSessionsTableOrderingComposer get sessionId {
    final $$WorkSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkShiftsTableOrderingComposer get shiftId {
    final $$WorkShiftsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shiftId,
      referencedTable: $db.workShifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkShiftsTableOrderingComposer(
            $db: $db,
            $table: $db.workShifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variantLabel => $composableBuilder(
    column: $table.variantLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<int> get quantityThousandths => $composableBuilder(
    column: $table.quantityThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPositive => $composableBuilder(
    column: $table.isPositive,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCostCents => $composableBuilder(
    column: $table.totalCostCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ServicePointsTableAnnotationComposer get servicePointId {
    final $$ServicePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableAnnotationComposer get variantId {
    final $$ProductVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkSessionsTableAnnotationComposer get sessionId {
    final $$WorkSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkShiftsTableAnnotationComposer get shiftId {
    final $$WorkShiftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shiftId,
      referencedTable: $db.workShifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkShiftsTableAnnotationComposer(
            $db: $db,
            $table: $db.workShifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovementsTable,
          MovementData,
          $$MovementsTableFilterComposer,
          $$MovementsTableOrderingComposer,
          $$MovementsTableAnnotationComposer,
          $$MovementsTableCreateCompanionBuilder,
          $$MovementsTableUpdateCompanionBuilder,
          (MovementData, $$MovementsTableReferences),
          MovementData,
          PrefetchHooks Function({
            bool servicePointId,
            bool productId,
            bool variantId,
            bool personId,
            bool sessionId,
            bool shiftId,
          })
        > {
  $$MovementsTableTableManager(_$AppDatabase db, $MovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> servicePointId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String?> variantId = const Value.absent(),
                Value<String?> variantLabel = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<int> quantityThousandths = const Value.absent(),
                Value<bool> isPositive = const Value.absent(),
                Value<int?> totalCostCents = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovementsCompanion(
                id: id,
                servicePointId: servicePointId,
                productId: productId,
                variantId: variantId,
                variantLabel: variantLabel,
                personId: personId,
                sessionId: sessionId,
                shiftId: shiftId,
                type: type,
                zone: zone,
                quantityThousandths: quantityThousandths,
                isPositive: isPositive,
                totalCostCents: totalCostCents,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String servicePointId,
                required String productId,
                Value<String?> variantId = const Value.absent(),
                Value<String?> variantLabel = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                required String type,
                required String zone,
                required int quantityThousandths,
                Value<bool> isPositive = const Value.absent(),
                Value<int?> totalCostCents = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MovementsCompanion.insert(
                id: id,
                servicePointId: servicePointId,
                productId: productId,
                variantId: variantId,
                variantLabel: variantLabel,
                personId: personId,
                sessionId: sessionId,
                shiftId: shiftId,
                type: type,
                zone: zone,
                quantityThousandths: quantityThousandths,
                isPositive: isPositive,
                totalCostCents: totalCostCents,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MovementsTable, MovementData>(table),
                  $$MovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                servicePointId = false,
                productId = false,
                variantId = false,
                personId = false,
                sessionId = false,
                shiftId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (servicePointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.servicePointId,
                            referencedTable: $$MovementsTableReferences
                                ._servicePointIdTable(db),
                            referencedColumn: $$MovementsTableReferences
                                ._servicePointIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $$MovementsTableReferences
                                ._productIdTable(db),
                            referencedColumn: $$MovementsTableReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (variantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.variantId,
                            referencedTable: $$MovementsTableReferences
                                ._variantIdTable(db),
                            referencedColumn: $$MovementsTableReferences
                                ._variantIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (personId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personId,
                            referencedTable: $$MovementsTableReferences
                                ._personIdTable(db),
                            referencedColumn: $$MovementsTableReferences
                                ._personIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$MovementsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$MovementsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (shiftId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.shiftId,
                            referencedTable: $$MovementsTableReferences
                                ._shiftIdTable(db),
                            referencedColumn: $$MovementsTableReferences
                                ._shiftIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovementsTable,
      MovementData,
      $$MovementsTableFilterComposer,
      $$MovementsTableOrderingComposer,
      $$MovementsTableAnnotationComposer,
      $$MovementsTableCreateCompanionBuilder,
      $$MovementsTableUpdateCompanionBuilder,
      (MovementData, $$MovementsTableReferences),
      MovementData,
      PrefetchHooks Function({
        bool servicePointId,
        bool productId,
        bool variantId,
        bool personId,
        bool sessionId,
        bool shiftId,
      })
    >;
typedef $$ReconciliationSnapshotsTableCreateCompanionBuilder =
    ReconciliationSnapshotsCompanion Function({
      Value<String> id,
      required String servicePointId,
      Value<String?> categoryId,
      Value<String?> productId,
      Value<String?> variantId,
      Value<String> countTarget,
      required String scopeLabel,
      required String baseUnit,
      Value<bool> allowDecimals,
      required int entriesThousandths,
      required int salesThousandths,
      required int otherOutThousandths,
      required int expectedWarehouseThousandths,
      required int expectedSalesThousandths,
      required int manualCountThousandths,
      required int differenceThousandths,
      Value<String?> note,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ReconciliationSnapshotsTableUpdateCompanionBuilder =
    ReconciliationSnapshotsCompanion Function({
      Value<String> id,
      Value<String> servicePointId,
      Value<String?> categoryId,
      Value<String?> productId,
      Value<String?> variantId,
      Value<String> countTarget,
      Value<String> scopeLabel,
      Value<String> baseUnit,
      Value<bool> allowDecimals,
      Value<int> entriesThousandths,
      Value<int> salesThousandths,
      Value<int> otherOutThousandths,
      Value<int> expectedWarehouseThousandths,
      Value<int> expectedSalesThousandths,
      Value<int> manualCountThousandths,
      Value<int> differenceThousandths,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ReconciliationSnapshotsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReconciliationSnapshotsTable,
          ReconciliationSnapshotData
        > {
  $$ReconciliationSnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ServicePointsTable _servicePointIdTable(_$AppDatabase db) =>
      db.servicePoints.createAlias(
        'reconciliation_snapshots__service_point_id__service_points__id',
      );

  $$ServicePointsTableProcessedTableManager get servicePointId {
    final $_column = $_itemColumn<String>('service_point_id')!;

    final manager = $$ServicePointsTableTableManager(
      $_db,
      $_db.servicePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_servicePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('reconciliation_snapshots__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _productIdTable(_$AppDatabase db) => db.products
      .createAlias('reconciliation_snapshots__product_id__products__id');

  $$ProductsTableProcessedTableManager? get productId {
    final $_column = $_itemColumn<String>('product_id');
    if ($_column == null) return null;
    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductVariantsTable _variantIdTable(_$AppDatabase db) =>
      db.productVariants.createAlias(
        'reconciliation_snapshots__variant_id__product_variants__id',
      );

  $$ProductVariantsTableProcessedTableManager? get variantId {
    final $_column = $_itemColumn<String>('variant_id');
    if ($_column == null) return null;
    final manager = $$ProductVariantsTableTableManager(
      $_db,
      $_db.productVariants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_variantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReconciliationSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $ReconciliationSnapshotsTable> {
  $$ReconciliationSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countTarget => $composableBuilder(
    column: $table.countTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scopeLabel => $composableBuilder(
    column: $table.scopeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowDecimals => $composableBuilder(
    column: $table.allowDecimals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entriesThousandths => $composableBuilder(
    column: $table.entriesThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salesThousandths => $composableBuilder(
    column: $table.salesThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get otherOutThousandths => $composableBuilder(
    column: $table.otherOutThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedWarehouseThousandths => $composableBuilder(
    column: $table.expectedWarehouseThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedSalesThousandths => $composableBuilder(
    column: $table.expectedSalesThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get manualCountThousandths => $composableBuilder(
    column: $table.manualCountThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get differenceThousandths => $composableBuilder(
    column: $table.differenceThousandths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ServicePointsTableFilterComposer get servicePointId {
    final $$ServicePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableFilterComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableFilterComposer get variantId {
    final $$ProductVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableFilterComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReconciliationSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReconciliationSnapshotsTable> {
  $$ReconciliationSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countTarget => $composableBuilder(
    column: $table.countTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scopeLabel => $composableBuilder(
    column: $table.scopeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowDecimals => $composableBuilder(
    column: $table.allowDecimals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entriesThousandths => $composableBuilder(
    column: $table.entriesThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salesThousandths => $composableBuilder(
    column: $table.salesThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get otherOutThousandths => $composableBuilder(
    column: $table.otherOutThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedWarehouseThousandths => $composableBuilder(
    column: $table.expectedWarehouseThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedSalesThousandths => $composableBuilder(
    column: $table.expectedSalesThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get manualCountThousandths => $composableBuilder(
    column: $table.manualCountThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get differenceThousandths => $composableBuilder(
    column: $table.differenceThousandths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServicePointsTableOrderingComposer get servicePointId {
    final $$ServicePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableOrderingComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableOrderingComposer get variantId {
    final $$ProductVariantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableOrderingComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReconciliationSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReconciliationSnapshotsTable> {
  $$ReconciliationSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get countTarget => $composableBuilder(
    column: $table.countTarget,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scopeLabel => $composableBuilder(
    column: $table.scopeLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baseUnit =>
      $composableBuilder(column: $table.baseUnit, builder: (column) => column);

  GeneratedColumn<bool> get allowDecimals => $composableBuilder(
    column: $table.allowDecimals,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entriesThousandths => $composableBuilder(
    column: $table.entriesThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salesThousandths => $composableBuilder(
    column: $table.salesThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get otherOutThousandths => $composableBuilder(
    column: $table.otherOutThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedWarehouseThousandths => $composableBuilder(
    column: $table.expectedWarehouseThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedSalesThousandths => $composableBuilder(
    column: $table.expectedSalesThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get manualCountThousandths => $composableBuilder(
    column: $table.manualCountThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get differenceThousandths => $composableBuilder(
    column: $table.differenceThousandths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ServicePointsTableAnnotationComposer get servicePointId {
    final $$ServicePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantsTableAnnotationComposer get variantId {
    final $$ProductVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.variantId,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReconciliationSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReconciliationSnapshotsTable,
          ReconciliationSnapshotData,
          $$ReconciliationSnapshotsTableFilterComposer,
          $$ReconciliationSnapshotsTableOrderingComposer,
          $$ReconciliationSnapshotsTableAnnotationComposer,
          $$ReconciliationSnapshotsTableCreateCompanionBuilder,
          $$ReconciliationSnapshotsTableUpdateCompanionBuilder,
          (
            ReconciliationSnapshotData,
            $$ReconciliationSnapshotsTableReferences,
          ),
          ReconciliationSnapshotData,
          PrefetchHooks Function({
            bool servicePointId,
            bool categoryId,
            bool productId,
            bool variantId,
          })
        > {
  $$ReconciliationSnapshotsTableTableManager(
    _$AppDatabase db,
    $ReconciliationSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReconciliationSnapshotsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReconciliationSnapshotsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReconciliationSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> servicePointId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> variantId = const Value.absent(),
                Value<String> countTarget = const Value.absent(),
                Value<String> scopeLabel = const Value.absent(),
                Value<String> baseUnit = const Value.absent(),
                Value<bool> allowDecimals = const Value.absent(),
                Value<int> entriesThousandths = const Value.absent(),
                Value<int> salesThousandths = const Value.absent(),
                Value<int> otherOutThousandths = const Value.absent(),
                Value<int> expectedWarehouseThousandths = const Value.absent(),
                Value<int> expectedSalesThousandths = const Value.absent(),
                Value<int> manualCountThousandths = const Value.absent(),
                Value<int> differenceThousandths = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationSnapshotsCompanion(
                id: id,
                servicePointId: servicePointId,
                categoryId: categoryId,
                productId: productId,
                variantId: variantId,
                countTarget: countTarget,
                scopeLabel: scopeLabel,
                baseUnit: baseUnit,
                allowDecimals: allowDecimals,
                entriesThousandths: entriesThousandths,
                salesThousandths: salesThousandths,
                otherOutThousandths: otherOutThousandths,
                expectedWarehouseThousandths: expectedWarehouseThousandths,
                expectedSalesThousandths: expectedSalesThousandths,
                manualCountThousandths: manualCountThousandths,
                differenceThousandths: differenceThousandths,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String servicePointId,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> variantId = const Value.absent(),
                Value<String> countTarget = const Value.absent(),
                required String scopeLabel,
                required String baseUnit,
                Value<bool> allowDecimals = const Value.absent(),
                required int entriesThousandths,
                required int salesThousandths,
                required int otherOutThousandths,
                required int expectedWarehouseThousandths,
                required int expectedSalesThousandths,
                required int manualCountThousandths,
                required int differenceThousandths,
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationSnapshotsCompanion.insert(
                id: id,
                servicePointId: servicePointId,
                categoryId: categoryId,
                productId: productId,
                variantId: variantId,
                countTarget: countTarget,
                scopeLabel: scopeLabel,
                baseUnit: baseUnit,
                allowDecimals: allowDecimals,
                entriesThousandths: entriesThousandths,
                salesThousandths: salesThousandths,
                otherOutThousandths: otherOutThousandths,
                expectedWarehouseThousandths: expectedWarehouseThousandths,
                expectedSalesThousandths: expectedSalesThousandths,
                manualCountThousandths: manualCountThousandths,
                differenceThousandths: differenceThousandths,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ReconciliationSnapshotsTable,
                    ReconciliationSnapshotData
                  >(table),
                  $$ReconciliationSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                servicePointId = false,
                categoryId = false,
                productId = false,
                variantId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (servicePointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.servicePointId,
                            referencedTable:
                                $$ReconciliationSnapshotsTableReferences
                                    ._servicePointIdTable(db),
                            referencedColumn:
                                $$ReconciliationSnapshotsTableReferences
                                    ._servicePointIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable:
                                $$ReconciliationSnapshotsTableReferences
                                    ._categoryIdTable(db),
                            referencedColumn:
                                $$ReconciliationSnapshotsTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable:
                                $$ReconciliationSnapshotsTableReferences
                                    ._productIdTable(db),
                            referencedColumn:
                                $$ReconciliationSnapshotsTableReferences
                                    ._productIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (variantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.variantId,
                            referencedTable:
                                $$ReconciliationSnapshotsTableReferences
                                    ._variantIdTable(db),
                            referencedColumn:
                                $$ReconciliationSnapshotsTableReferences
                                    ._variantIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ReconciliationSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReconciliationSnapshotsTable,
      ReconciliationSnapshotData,
      $$ReconciliationSnapshotsTableFilterComposer,
      $$ReconciliationSnapshotsTableOrderingComposer,
      $$ReconciliationSnapshotsTableAnnotationComposer,
      $$ReconciliationSnapshotsTableCreateCompanionBuilder,
      $$ReconciliationSnapshotsTableUpdateCompanionBuilder,
      (ReconciliationSnapshotData, $$ReconciliationSnapshotsTableReferences),
      ReconciliationSnapshotData,
      PrefetchHooks Function({
        bool servicePointId,
        bool categoryId,
        bool productId,
        bool variantId,
      })
    >;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<String> id,
      required String code,
      required String name,
      Value<String?> description,
      Value<bool> isActive,
      Value<bool> isSystem,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> name,
      Value<String?> description,
      Value<bool> isActive,
      Value<bool> isSystem,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ExpenseCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryData
        > {
  $$ExpenseCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ExpensesTable, List<ExpenseData>>
  _expensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'expense_categories__id__expenses__category_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryData,
          $$ExpenseCategoriesTableFilterComposer,
          $$ExpenseCategoriesTableOrderingComposer,
          $$ExpenseCategoriesTableAnnotationComposer,
          $$ExpenseCategoriesTableCreateCompanionBuilder,
          $$ExpenseCategoriesTableUpdateCompanionBuilder,
          (ExpenseCategoryData, $$ExpenseCategoriesTableReferences),
          ExpenseCategoryData,
          PrefetchHooks Function({bool expensesRefs})
        > {
  $$ExpenseCategoriesTableTableManager(
    _$AppDatabase db,
    $ExpenseCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoriesCompanion(
                id: id,
                code: code,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String code,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExpenseCategoriesCompanion.insert(
                id: id,
                code: code,
                name: name,
                description: description,
                isActive: isActive,
                isSystem: isSystem,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseCategoriesTable, ExpenseCategoryData>(
                    table,
                  ),
                  $$ExpenseCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({expensesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (expensesRefs) db.expenses],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (expensesRefs)
                    await $_getPrefetchedDataByColumns<
                      ExpenseCategoryData,
                      $ExpenseCategoriesTable,
                      ExpenseData,
                      $ExpensesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExpenseCategoriesTableReferences
                          ._expensesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExpenseCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).expensesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExpenseCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseCategoriesTable,
      ExpenseCategoryData,
      $$ExpenseCategoriesTableFilterComposer,
      $$ExpenseCategoriesTableOrderingComposer,
      $$ExpenseCategoriesTableAnnotationComposer,
      $$ExpenseCategoriesTableCreateCompanionBuilder,
      $$ExpenseCategoriesTableUpdateCompanionBuilder,
      (ExpenseCategoryData, $$ExpenseCategoriesTableReferences),
      ExpenseCategoryData,
      PrefetchHooks Function({bool expensesRefs})
    >;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  required String concept,
  required int amountCents,
  required String categoryId,
  required String servicePointId,
  Value<String?> personId,
  Value<String?> registeredByPersonId,
  Value<String?> sessionId,
  Value<String?> note,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  Value<String> concept,
  Value<int> amountCents,
  Value<String> categoryId,
  Value<String> servicePointId,
  Value<String?> personId,
  Value<String?> registeredByPersonId,
  Value<String?> sessionId,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ExpensesTableReferences
    extends BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseData> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExpenseCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .expenseCategories
      .createAlias('expenses__category_id__expense_categories__id');

  $$ExpenseCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ServicePointsTable _servicePointIdTable(_$AppDatabase db) => db
      .servicePoints
      .createAlias('expenses__service_point_id__service_points__id');

  $$ServicePointsTableProcessedTableManager get servicePointId {
    final $_column = $_itemColumn<String>('service_point_id')!;

    final manager = $$ServicePointsTableTableManager(
      $_db,
      $_db.servicePoints,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_servicePointIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PeopleTable _personIdTable(_$AppDatabase db) =>
      db.people.createAlias('expenses__person_id__people__id');

  $$PeopleTableProcessedTableManager? get personId {
    final $_column = $_itemColumn<String>('person_id');
    if ($_column == null) return null;
    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PeopleTable _registeredByPersonIdTable(_$AppDatabase db) =>
      db.people.createAlias('expenses__registered_by_person_id__people__id');

  $$PeopleTableProcessedTableManager? get registeredByPersonId {
    final $_column = $_itemColumn<String>('registered_by_person_id');
    if ($_column == null) return null;
    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _registeredByPersonIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.workSessions.createAlias('expenses__session_id__work_sessions__id');

  $$WorkSessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<String>('session_id');
    if ($_column == null) return null;
    final manager = $$WorkSessionsTableTableManager(
      $_db,
      $_db.workSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get concept => $composableBuilder(
    column: $table.concept,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServicePointsTableFilterComposer get servicePointId {
    final $$ServicePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableFilterComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableFilterComposer get registeredByPersonId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.registeredByPersonId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkSessionsTableFilterComposer get sessionId {
    final $$WorkSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get concept => $composableBuilder(
    column: $table.concept,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServicePointsTableOrderingComposer get servicePointId {
    final $$ServicePointsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableOrderingComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableOrderingComposer get registeredByPersonId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.registeredByPersonId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkSessionsTableOrderingComposer get sessionId {
    final $$WorkSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get concept =>
      $composableBuilder(column: $table.concept, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ServicePointsTableAnnotationComposer get servicePointId {
    final $$ServicePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.servicePointId,
      referencedTable: $db.servicePoints,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.servicePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PeopleTableAnnotationComposer get registeredByPersonId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.registeredByPersonId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkSessionsTableAnnotationComposer get sessionId {
    final $$WorkSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          ExpenseData,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (ExpenseData, $$ExpensesTableReferences),
          ExpenseData,
          PrefetchHooks Function({
            bool categoryId,
            bool servicePointId,
            bool personId,
            bool registeredByPersonId,
            bool sessionId,
          })
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> concept = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> servicePointId = const Value.absent(),
                Value<String?> personId = const Value.absent(),
                Value<String?> registeredByPersonId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                concept: concept,
                amountCents: amountCents,
                categoryId: categoryId,
                servicePointId: servicePointId,
                personId: personId,
                registeredByPersonId: registeredByPersonId,
                sessionId: sessionId,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String concept,
                required int amountCents,
                required String categoryId,
                required String servicePointId,
                Value<String?> personId = const Value.absent(),
                Value<String?> registeredByPersonId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                concept: concept,
                amountCents: amountCents,
                categoryId: categoryId,
                servicePointId: servicePointId,
                personId: personId,
                registeredByPersonId: registeredByPersonId,
                sessionId: sessionId,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, ExpenseData>(table),
                  $$ExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                servicePointId = false,
                personId = false,
                registeredByPersonId = false,
                sessionId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$ExpensesTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$ExpensesTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (servicePointId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.servicePointId,
                            referencedTable: $$ExpensesTableReferences
                                ._servicePointIdTable(db),
                            referencedColumn: $$ExpensesTableReferences
                                ._servicePointIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (personId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personId,
                            referencedTable: $$ExpensesTableReferences
                                ._personIdTable(db),
                            referencedColumn: $$ExpensesTableReferences
                                ._personIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (registeredByPersonId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.registeredByPersonId,
                            referencedTable: $$ExpensesTableReferences
                                ._registeredByPersonIdTable(db),
                            referencedColumn: $$ExpensesTableReferences
                                ._registeredByPersonIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$ExpensesTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$ExpensesTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      ExpenseData,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (ExpenseData, $$ExpensesTableReferences),
      ExpenseData,
      PrefetchHooks Function({
        bool categoryId,
        bool servicePointId,
        bool personId,
        bool registeredByPersonId,
        bool sessionId,
      })
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$PackagesTableTableManager get packages =>
      $$PackagesTableTableManager(_db, _db.packages);
  $$ProductPackagesTableTableManager get productPackages =>
      $$ProductPackagesTableTableManager(_db, _db.productPackages);
  $$VariantAttributesTableTableManager get variantAttributes =>
      $$VariantAttributesTableTableManager(_db, _db.variantAttributes);
  $$VariantAttributeValuesTableTableManager get variantAttributeValues =>
      $$VariantAttributeValuesTableTableManager(
        _db,
        _db.variantAttributeValues,
      );
  $$ProductVariantsTableTableManager get productVariants =>
      $$ProductVariantsTableTableManager(_db, _db.productVariants);
  $$ProductVariantValuesTableTableManager get productVariantValues =>
      $$ProductVariantValuesTableTableManager(_db, _db.productVariantValues);
  $$ProductOptionalAttributesTableTableManager get productOptionalAttributes =>
      $$ProductOptionalAttributesTableTableManager(
        _db,
        _db.productOptionalAttributes,
      );
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db, _db.people);
  $$ServicePointsTableTableManager get servicePoints =>
      $$ServicePointsTableTableManager(_db, _db.servicePoints);
  $$PointStocksTableTableManager get pointStocks =>
      $$PointStocksTableTableManager(_db, _db.pointStocks);
  $$WorkSessionsTableTableManager get workSessions =>
      $$WorkSessionsTableTableManager(_db, _db.workSessions);
  $$WorkShiftsTableTableManager get workShifts =>
      $$WorkShiftsTableTableManager(_db, _db.workShifts);
  $$MovementsTableTableManager get movements =>
      $$MovementsTableTableManager(_db, _db.movements);
  $$ReconciliationSnapshotsTableTableManager get reconciliationSnapshots =>
      $$ReconciliationSnapshotsTableTableManager(
        _db,
        _db.reconciliationSnapshots,
      );
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
}
