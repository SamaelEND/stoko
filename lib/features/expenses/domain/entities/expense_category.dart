import 'package:equatable/equatable.dart';

/// Categoría global para agrupar gastos operativos.
final class ExpenseCategory extends Equatable {
  const ExpenseCategory({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.isActive = true,
    required this.createdAt,
  });

  final int id;
  final String code;
  final String name;
  final String? description;
  final bool isActive;
  final DateTime createdAt;

  ExpenseCategory copyWith({
    int? id,
    String? code,
    String? name,
    String? description,
    bool clearDescription = false,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ExpenseCategory(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, code, name, description, isActive, createdAt];
}
