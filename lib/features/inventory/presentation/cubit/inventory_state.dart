import 'package:equatable/equatable.dart';

import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement.dart';

enum InventoryStatus { initial, loading, loaded, failure }

final class InventoryState extends Equatable {
  const InventoryState({
    this.status = InventoryStatus.initial,
    this.servicePointId,
    this.items = const [],
    this.recentMovements = const [],
    this.isSubmitting = false,
    this.errorMessage,
  });

  final InventoryStatus status;
  final String? servicePointId;
  final List<InventoryItem> items;
  final List<Movement> recentMovements;
  final bool isSubmitting;
  final String? errorMessage;

  InventoryState copyWith({
    InventoryStatus? status,
    String? servicePointId,
    bool clearServicePointId = false,
    List<InventoryItem>? items,
    List<Movement>? recentMovements,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InventoryState(
      status: status ?? this.status,
      servicePointId: clearServicePointId
          ? null
          : (servicePointId ?? this.servicePointId),
      items: items ?? this.items,
      recentMovements: recentMovements ?? this.recentMovements,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    servicePointId,
    items,
    recentMovements,
    isSubmitting,
    errorMessage,
  ];
}
