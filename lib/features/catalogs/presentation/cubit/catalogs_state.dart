import 'package:equatable/equatable.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/package.dart';
import '../../domain/entities/person.dart';
import '../../domain/entities/product.dart';

enum CatalogsStatus { initial, loading, loaded, failure }

final class CatalogsState extends Equatable {
  const CatalogsState({
    this.status = CatalogsStatus.initial,
    this.categories = const [],
    this.packages = const [],
    this.products = const [],
    this.people = const [],
    this.isSubmitting = false,
    this.errorMessage,
    this.lastSelectedProductCategoryId,
  });

  final CatalogsStatus status;
  final List<Category> categories;
  final List<Package> packages;
  final List<Product> products;
  final List<Person> people;
  final bool isSubmitting;
  final String? errorMessage;
  final int? lastSelectedProductCategoryId;

  List<Category> get activeCategories =>
      categories.where((c) => c.isActive).toList(growable: false);

  List<Package> get activePackages =>
      packages.where((p) => p.isActive).toList(growable: false);

  CatalogsState copyWith({
    CatalogsStatus? status,
    List<Category>? categories,
    List<Package>? packages,
    List<Product>? products,
    List<Person>? people,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    int? lastSelectedProductCategoryId,
  }) {
    return CatalogsState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      packages: packages ?? this.packages,
      products: products ?? this.products,
      people: people ?? this.people,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSelectedProductCategoryId:
          lastSelectedProductCategoryId ?? this.lastSelectedProductCategoryId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    categories,
    packages,
    products,
    people,
    isSubmitting,
    errorMessage,
    lastSelectedProductCategoryId,
  ];
}
