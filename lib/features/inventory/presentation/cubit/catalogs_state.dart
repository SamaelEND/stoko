import 'package:equatable/equatable.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/package.dart';
import '../../../people/domain/entities/person.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/variant_attribute.dart';

enum CatalogsStatus { initial, loading, loaded, failure }

final class CatalogsState extends Equatable {
  const CatalogsState({
    this.status = CatalogsStatus.initial,
    this.categories = const [],
    this.packages = const [],
    this.variantAttributes = const [],
    this.products = const [],
    this.people = const [],
    this.isSubmitting = false,
    this.errorMessage,
    this.lastSelectedProductCategoryId,
  });

  final CatalogsStatus status;
  final List<Category> categories;
  final List<Package> packages;
  final List<VariantAttribute> variantAttributes;
  final List<Product> products;
  final List<Person> people;
  final bool isSubmitting;
  final String? errorMessage;
  final String? lastSelectedProductCategoryId;

  List<Category> get activeCategories =>
      categories.where((c) => c.isActive).toList(growable: false);

  List<Package> get activePackages =>
      packages.where((p) => p.isActive).toList(growable: false);

  List<VariantAttribute> get activeVariantAttributes =>
      variantAttributes.where((a) => a.isActive).toList(growable: false);

  CatalogsState copyWith({
    CatalogsStatus? status,
    List<Category>? categories,
    List<Package>? packages,
    List<VariantAttribute>? variantAttributes,
    List<Product>? products,
    List<Person>? people,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? lastSelectedProductCategoryId,
  }) {
    return CatalogsState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      packages: packages ?? this.packages,
      variantAttributes: variantAttributes ?? this.variantAttributes,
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
    variantAttributes,
    products,
    people,
    isSubmitting,
    errorMessage,
    lastSelectedProductCategoryId,
  ];
}
