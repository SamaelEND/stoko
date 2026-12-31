import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../entities/backup_info.dart';
import '../repositories/backup_repository.dart';

/// Obtiene el estado actual de la base de datos local y el último respaldo.
final class GetBackupInfoUseCase {
  const GetBackupInfoUseCase(this._repository);

  final BackupRepository _repository;

  Future<Result<BackupInfo>> call() => _repository.getBackupInfo();
}

/// Exporta una copia consistente (post-checkpoint WAL) de la base `.db`.
final class ExportBackupUseCase {
  const ExportBackupUseCase(this._repository);

  final BackupRepository _repository;

  Future<Result<BackupExportResult?>> call({String? destinationPath}) {
    return _repository.exportBackup(destinationPath: destinationPath);
  }
}

/// Valida y restaura un archivo `.db` de Stoko reiniciando la base activa.
final class RestoreBackupUseCase {
  const RestoreBackupUseCase(this._repository);

  final BackupRepository _repository;

  Future<Result<void>> call(String sourcePath) async {
    final trimmed = sourcePath.trim();
    if (trimmed.isEmpty) {
      return const FailureResult(
        ValidationFailure('Selecciona un archivo de respaldo válido (.db).'),
      );
    }
    return _repository.restoreBackup(trimmed);
  }
}
