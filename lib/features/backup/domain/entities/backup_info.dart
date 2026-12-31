import 'package:equatable/equatable.dart';

/// Información de estado de la base de datos SQLite local y del último respaldo.
final class BackupInfo extends Equatable {
  const BackupInfo({
    required this.databasePath,
    required this.databaseSizeBytes,
    required this.schemaVersion,
    this.lastModifiedAt,
    this.lastBackupAt,
  });

  final String databasePath;
  final int databaseSizeBytes;
  final int schemaVersion;
  final DateTime? lastModifiedAt;
  final DateTime? lastBackupAt;

  @override
  List<Object?> get props => [
    databasePath,
    databaseSizeBytes,
    schemaVersion,
    lastModifiedAt,
    lastBackupAt,
  ];
}

/// Resultado de una exportación exitosa de respaldo `.db`.
final class BackupExportResult extends Equatable {
  const BackupExportResult({
    required this.exportedPath,
    required this.fileSizeBytes,
    required this.exportedAt,
  });

  final String exportedPath;
  final int fileSizeBytes;
  final DateTime exportedAt;

  @override
  List<Object?> get props => [exportedPath, fileSizeBytes, exportedAt];
}
