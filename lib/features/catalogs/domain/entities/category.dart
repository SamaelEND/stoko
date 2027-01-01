import 'package:equatable/equatable.dart';

/// Categoría reutilizable para organizar productos, filtros y reportes.
final class Category extends Equatable {
  const Category({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.isActive = true,
  });

  final int id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;

  bool get hasDescription =>
      description != null && description!.trim().isNotEmpty;

  Category copyWith({
    int? id,
    String? code,
    String? name,
    String? description,
    bool clearDescription = false,
    bool? isActive,
  }) {
    return Category(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, code, name, description, isActive];
}
