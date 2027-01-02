import 'package:equatable/equatable.dart';

/// Persona registrada para etiquetar consumos internos o ventas.
final class Person extends Equatable {
  const Person({
    required this.id,
    required this.name,
    this.alias,
    this.canAttend = true,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String? alias;
  final bool canAttend;
  final bool isActive;

  bool get hasAlias => alias != null && alias!.trim().isNotEmpty;

  String get displayName => hasAlias ? alias!.trim() : name;

  Person copyWith({
    String? id,
    String? name,
    String? alias,
    bool clearAlias = false,
    bool? canAttend,
    bool? isActive,
  }) {
    return Person(
      id: id ?? this.id,
      name: name ?? this.name,
      alias: clearAlias ? null : (alias ?? this.alias),
      canAttend: canAttend ?? this.canAttend,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, name, alias, canAttend, isActive];
}
