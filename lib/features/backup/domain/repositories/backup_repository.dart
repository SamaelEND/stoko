import '../../../../core/error/result.dart';
import '../entities/backup_info.dart';

/// Contrato de dominio para consultar, exportar y restaurar respaldos SQLite (`.db`).
abstract interface class BackupRepository {
  /// Obtiene metadatos de la base activa y fecha del último respaldo.
  Future<Result<BackupInfo>> getBackupInfo();

  /// Ejecuta `PRAGMA wal_checkpoint(TRUNCATE)` y exporta el archivo `.db`.
  /// Si [destinationPath] es nulo, solicita ubicación al usuario mediante el selector nativo.
  Future<Result<BackupExportResult?>> exportBackup({String? destinationPath});

  /// Valida integridad y esquema de [sourcePath] sin alterar la base activa.
  Future<Result<void>> validateBackupFile(String sourcePath);

  /// Valida [sourcePath], reemplaza la base activa de forma segura y reinicia `AppDatabase`.
  Future<Result<void>> restoreBackup(String sourcePath);
}
