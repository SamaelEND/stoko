import 'package:equatable/equatable.dart';

import '../../../../core/value_objects/money.dart';

/// Total de gasto agrupado por categoría para el resumen del período.
final class ExpenseCategoryTotal extends Equatable {
  const ExpenseCategoryTotal({
    required this.categoryId,
    required this.categoryName,
    required this.totalAmount,
    required this.count,
  });

  final String categoryId;
  final String categoryName;
  final Money totalAmount;
  final int count;

  @override
  List<Object?> get props => [categoryId, categoryName, totalAmount, count];
}

/// Resumen agregado de los gastos del filtro activo.
final class ExpenseSummary extends Equatable {
  const ExpenseSummary({
    required this.totalAmount,
    this.count = 0,
    this.byCategory = const [],
  });

  final Money totalAmount;
  final int count;
  final List<ExpenseCategoryTotal> byCategory;

  @override
  List<Object?> get props => [totalAmount, count, byCategory];
}
