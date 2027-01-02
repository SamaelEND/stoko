import 'package:equatable/equatable.dart';

/// Valor reutilizable de un atributo de variante (ej. Negro, M, Abierta).
final class VariantAttributeValue extends Equatable {
  const VariantAttributeValue({
    required this.id,
    required this.attributeId,
    required this.name,
    this.attributeName = '',
    this.isActive = true,
    this.isSystem = false,
  });

  final String id;
  final String attributeId;
  final String name;
  final String attributeName;
  final bool isActive;
  final bool isSystem;

  VariantAttributeValue copyWith({
    String? id,
    String? attributeId,
    String? name,
    String? attributeName,
    bool? isActive,
    bool? isSystem,
  }) {
    return VariantAttributeValue(
      id: id ?? this.id,
      attributeId: attributeId ?? this.attributeId,
      name: name ?? this.name,
      attributeName: attributeName ?? this.attributeName,
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
    );
  }

  @override
  List<Object?> get props => [
    id,
    attributeId,
    name,
    attributeName,
    isActive,
    isSystem,
  ];
}

/// Atributo global de variante reutilizable entre productos (ej. Color, Talla, Tipo).
final class VariantAttribute extends Equatable {
  const VariantAttribute({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
    this.isSystem = false,
    this.values = const [],
  });

  final String id;
  final String name;
  final String? description;
  final bool isActive;
  final bool isSystem;
  final List<VariantAttributeValue> values;

  bool get hasDescription =>
      description != null && description!.trim().isNotEmpty;

  List<VariantAttributeValue> get activeValues =>
      values.where((v) => v.isActive).toList(growable: false);

  VariantAttribute copyWith({
    String? id,
    String? name,
    String? description,
    bool clearDescription = false,
    bool? isActive,
    bool? isSystem,
    List<VariantAttributeValue>? values,
  }) {
    return VariantAttribute(
      id: id ?? this.id,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
      values: values ?? this.values,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    isActive,
    isSystem,
    values,
  ];
}
