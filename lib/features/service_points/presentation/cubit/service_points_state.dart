import 'package:equatable/equatable.dart';

import '../../domain/entities/service_point.dart';

enum ServicePointsStatus { initial, loading, loaded, failure }

final class ServicePointsState extends Equatable {
  const ServicePointsState({
    this.status = ServicePointsStatus.initial,
    this.servicePoints = const [],
    this.activePointId,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final ServicePointsStatus status;
  final List<ServicePoint> servicePoints;
  final String? activePointId;
  final bool isSubmitting;
  final String? errorMessage;

  ServicePoint? get activePoint {
    if (activePointId == null) return null;
    for (final point in servicePoints) {
      if (point.id == activePointId) return point;
    }
    return null;
  }

  List<ServicePoint> get activePoints =>
      servicePoints.where((p) => p.isActive).toList(growable: false);

  ServicePointsState copyWith({
    ServicePointsStatus? status,
    List<ServicePoint>? servicePoints,
    String? activePointId,
    bool clearActivePointId = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ServicePointsState(
      status: status ?? this.status,
      servicePoints: servicePoints ?? this.servicePoints,
      activePointId: clearActivePointId
          ? null
          : (activePointId ?? this.activePointId),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    servicePoints,
    activePointId,
    isSubmitting,
    errorMessage,
  ];
}
