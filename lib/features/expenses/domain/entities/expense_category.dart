import 'package:equatable/equatable.dart';

/// Categoría global para agrupar gastos operativos.
final class ExpenseCategory extends Equatable {
  const ExpenseCategory({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.isActive = true,
    this.isSystem = false,
    required this.createdAt,
  });

  final String id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;
  final bool isSystem;
  final DateTime createdAt;

  ExpenseCategory copyWith({
    String? id,
    String? code,
    String? name,
    String? description,
    bool clearDescription = false,
    bool? isActive,
    bool? isSystem,
    DateTime? createdAt,
  }) {
    return ExpenseCategory(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      isActive: isActive ?? this.isActive,
      isSystem: isSystem ?? this.isSystem,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    description,
    isActive,
    isSystem,
    createdAt,
  ];
}
