# `lib/features/backup/data/repositories`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `backup_repository_impl.dart` | Implementa exportación `.db` con `WAL checkpoint`, validación de integridad/esquema v1 (18 tablas) y restauración segura con rollback. | Registrado en `lib/core/di/injection.dart` como `BackupRepository`. |
