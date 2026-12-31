# features/backup

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `domain/entities/backup_info.dart` | Entidades `BackupInfo` y `BackupExportResult` para estado y exportación `.db`. | En casos de uso, `BackupCubit` y `BackupView`. |
| `domain/repositories/backup_repository.dart` | Contrato abstracto para consultar, validar, exportar y restaurar `.db`. | Implementado en `BackupRepositoryImpl` e inyectado en `get_it`. |
| `domain/usecases/backup_usecases.dart` | Casos de uso `GetBackupInfoUseCase`, `ExportBackupUseCase` y `RestoreBackupUseCase`. | Invocados por `BackupCubit`. |
| `data/repositories/backup_repository_impl.dart` | Respaldo con `PRAGMA wal_checkpoint(TRUNCATE)`, validación SQLite/esquema y restauración con rollback. | Registrado como singleton en `lib/core/di/injection.dart`. |
| `presentation/cubit/backup_state.dart` | Estado inmutable de carga, exportación y restauración. | Emitido por `BackupCubit`. |
| `presentation/cubit/backup_cubit.dart` | Coordina consulta de estado, exportación y restauración desde la UI. | Provisto en el shell (`app_router.dart`). |
| `presentation/views/backup_view.dart` | Pantalla adaptativa de Respaldo SQLite con cards de estado, exportar y restaurar. | Rama `/backup` del `StatefulShellRoute`. |
