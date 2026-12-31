# `lib/features/backup/presentation/cubit`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `backup_cubit.dart` | Coordina carga de metadatos, exportación y restauración de respaldos `.db`. | Provisto en `app_router.dart` y consumido en `BackupView` y `SettingsView`. |
| `backup_state.dart` | Estado inmutable de respaldo (`loading`, `ready`, `failure`, `isExporting`, `isRestoring`). | Emitido por `BackupCubit`. |
