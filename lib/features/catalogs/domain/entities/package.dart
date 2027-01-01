import 'package:equatable/equatable.dart';

/// Presentación o empaque del catálogo global compartido entre productos.
final class Package extends Equatable {
  const Package({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
  });

  final int id;
  final String name;
  final String? description;
  final bool isActive;

  bool get hasDescription =>
      description != null && description!.trim().isNotEmpty;

  Package copyWith({
    int? id,
    String? name,
    String? description,
    bool clearDescription = false,
    bool? isActive,
  }) {
    return Package(
      id: id ?? this.id,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, name, description, isActive];
}
