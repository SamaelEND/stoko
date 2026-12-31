import 'package:equatable/equatable.dart';

import '../../domain/entities/backup_info.dart';

enum BackupStatus { initial, loading, ready, failure }

/// Estado inmutable del módulo de respaldo y restauración SQLite.
final class BackupState extends Equatable {
  const BackupState({
    this.status = BackupStatus.initial,
    this.info,
    this.isExporting = false,
    this.isRestoring = false,
    this.lastExportedPath,
    this.errorMessage,
  });

  final BackupStatus status;
  final BackupInfo? info;
  final bool isExporting;
  final bool isRestoring;
  final String? lastExportedPath;
  final String? errorMessage;

  bool get isBusy => isExporting || isRestoring;

  BackupState copyWith({
    BackupStatus? status,
    BackupInfo? info,
    bool? isExporting,
    bool? isRestoring,
    String? lastExportedPath,
    bool clearLastExportedPath = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BackupState(
      status: status ?? this.status,
      info: info ?? this.info,
      isExporting: isExporting ?? this.isExporting,
      isRestoring: isRestoring ?? this.isRestoring,
      lastExportedPath: clearLastExportedPath
          ? null
          : (lastExportedPath ?? this.lastExportedPath),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    info,
    isExporting,
    isRestoring,
    lastExportedPath,
    errorMessage,
  ];
}
