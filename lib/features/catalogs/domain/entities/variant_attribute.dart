import 'package:equatable/equatable.dart';

/// Valor reutilizable de un atributo de variante (ej. Negro, M, Abierta).
final class VariantAttributeValue extends Equatable {
  const VariantAttributeValue({
    required this.id,
    required this.attributeId,
    required this.name,
    this.attributeName = '',
    this.isActive = true,
  });

  final int id;
  final int attributeId;
  final String name;
  final String attributeName;
  final bool isActive;

  VariantAttributeValue copyWith({
    int? id,
    int? attributeId,
    String? name,
    String? attributeName,
    bool? isActive,
  }) {
    return VariantAttributeValue(
      id: id ?? this.id,
      attributeId: attributeId ?? this.attributeId,
      name: name ?? this.name,
      attributeName: attributeName ?? this.attributeName,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, attributeId, name, attributeName, isActive];
}

/// Atributo global de variante reutilizable entre productos (ej. Color, Talla, Tipo).
final class VariantAttribute extends Equatable {
  const VariantAttribute({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
    this.values = const [],
  });

  final int id;
  final String name;
  final String? description;
  final bool isActive;
  final List<VariantAttributeValue> values;

  bool get hasDescription =>
      description != null && description!.trim().isNotEmpty;

  List<VariantAttributeValue> get activeValues =>
      values.where((v) => v.isActive).toList(growable: false);

  VariantAttribute copyWith({
    int? id,
    String? name,
    String? description,
    bool clearDescription = false,
    bool? isActive,
    List<VariantAttributeValue>? values,
  }) {
    return VariantAttribute(
      id: id ?? this.id,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      isActive: isActive ?? this.isActive,
      values: values ?? this.values,
    );
  }

  @override
  List<Object?> get props => [id, name, description, isActive, values];
}
