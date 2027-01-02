import 'package:equatable/equatable.dart';

import 'service_point_status.dart';

/// Lugar, evento o jornada independiente con su propio inventario y zona horaria IANA.
final class ServicePoint extends Equatable {
  const ServicePoint({
    required this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    this.status = ServicePointStatus.active,
    this.timezone = 'America/Merida',
    this.originPointId,
  });

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final ServicePointStatus status;
  final String timezone;
  final String? originPointId;

  bool get isActive => status == ServicePointStatus.active;

  ServicePoint copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    ServicePointStatus? status,
    String? timezone,
    String? originPointId,
    bool clearOriginPointId = false,
  }) {
    return ServicePoint(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      status: status ?? this.status,
      timezone: timezone ?? this.timezone,
      originPointId: clearOriginPointId
          ? null
          : (originPointId ?? this.originPointId),
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    startDate,
    endDate,
    status,
    timezone,
    originPointId,
  ];
}
