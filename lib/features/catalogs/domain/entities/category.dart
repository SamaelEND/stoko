import 'package:equatable/equatable.dart';

/// Categoría reutilizable para organizar productos, filtros y reportes.
final class Category extends Equatable {
  const Category({
    required this.id,
    required this.code,
    required this.name,
    this.isActive = true,
  });

  final int id;
  final String code;
  final String name;
  final bool isActive;

  Category copyWith({int? id, String? code, String? name, bool? isActive}) {
    return Category(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, code, name, isActive];
}
